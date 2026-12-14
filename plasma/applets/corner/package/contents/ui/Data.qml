import QtQuick
import "WeatherCodes.js" as WC
import "Http.js" as Http

// Clock, weather and holiday data. Not tied to Plasma; the test page uses it too.
Item {
    id: d

    property var cfg                     // settings (Plasmoid.configuration or a test object)
    // Place, cache and accent come from the settings; tests and previews may set the values directly
    property string placeName: cfg && cfg.placeName ? cfg.placeName : ""
    property real latitude: cfg && cfg.latitude ? cfg.latitude : 0
    property real longitude: cfg && cfg.longitude ? cfg.longitude : 0
    property string cachedJson: cfg && cfg.cachedWeather ? cfg.cachedWeather : ""
    // No request reaches the weather service until a place is chosen
    readonly property bool hasPlace: placeName !== ""
    property color systemAccent: "#4c8bd6"
    property color accent: cfg && cfg.useSystemAccent === false && cfg.accentColor ? cfg.accentColor : systemAccent
    // When off the clock stands still and nothing goes to the network: tests and previews feed the data
    property bool autoRefresh: true

    // Language, date names, first day of the week and units follow the system locale
    readonly property var loc: Qt.locale()
    property date now: new Date()

    // Units: 0 automatic (imperial only where the locale uses US units), 1 metric, 2 imperial.
    // Weather always arrives in °C and km/h; only the display is converted.
    readonly property bool imperial: {
        var u = cfg && cfg.units !== undefined ? cfg.units : 0;
        return u === 2 || (u === 0 && loc.measurementSystem === Locale.ImperialUSSystem);
    }
    // Holiday country: the setting, otherwise the country of the system locale ("tr_TR" -> "TR")
    readonly property string holidayCountry: {
        var c = cfg && cfg.holidayCountry ? String(cfg.holidayCountry).trim() : "";
        if (c === "") c = loc.name.split("_")[1] || "";
        return /^[A-Za-z]{2}$/.test(c) ? c.toUpperCase() : "";
    }

    property var weather: null
    property bool loading: false
    property string error: ""
    property date updatedAt
    property var holidays: ({})          // "YYYY-MM-DD" -> name
    property var _holidayYears: ({})
    property string _holidaysCountry: ""     // the country the holidays were requested for
    // Pending network requests: cancelled when this object is destroyed (Http.js)
    property var _requests: []
    Component.onDestruction: Http.cancelAll(_requests)

    // ---- Formatting ----
    function pad(n) { return n < 10 ? "0" + n : "" + n }
    function isoDate(dt) { return dt.getFullYear() + "-" + pad(dt.getMonth() + 1) + "-" + pad(dt.getDate()) }
    function parseIso(s) {             // "2026-11-11" or "2026-11-11T06:00" (local time)
        var dt = new Date(+s.substr(0, 4), +s.substr(5, 2) - 1, +s.substr(8, 2));
        if (s.length > 10) dt.setHours(+s.substr(11, 2), +s.substr(14, 2));
        return dt;
    }
    function upper(s) { return s.toLocaleUpperCase(loc.name.replace("_", "-")) }
    function monthName(m) { return loc.standaloneMonthName(m, Locale.LongFormat) }
    function dayName(dt, short) { return loc.dayName(dt.getDay(), short ? Locale.ShortFormat : Locale.LongFormat) }
    // A date in the pattern the translation gives; untranslated, in `fallback` (a Qt date format)
    function datePattern(translated, source, fallback) {
        return translated !== source ? translated : fallback;
    }
    function formatDate(dt, pattern) { return dt.toLocaleDateString(loc, pattern) }
    function isoWeek(dt) {             // ISO 8601 week number
        var t = new Date(dt.getFullYear(), dt.getMonth(), dt.getDate());
        t.setDate(t.getDate() + 3 - (t.getDay() + 6) % 7);
        var w1 = new Date(t.getFullYear(), 0, 4);
        return 1 + Math.round(((t - w1) / 86400000 - 3 + (w1.getDay() + 6) % 7) / 7);
    }
    // Temperatures arrive in °C
    function deg(c) { return Math.round(imperial ? c * 9 / 5 + 32 : c) + "°" }
    function percentText(v) { return Tr.i18nc("@label percent value", "%1%", v) }
    function windText(kmh) {
        return imperial ? Tr.i18nc("@label wind speed", "%1 mph", Math.round(kmh / 1.609344))
                        : Tr.i18nc("@label wind speed", "%1 km/h", Math.round(kmh));
    }

    // 24-hour clock unless the locale writes the time with AM/PM
    readonly property bool clock24: loc.timeFormat(Locale.ShortFormat).toLowerCase().indexOf("a") < 0
    function clockText(dt) {
        return clock24 ? pad(dt.getHours()) + ":" + pad(dt.getMinutes())
                       : ((dt.getHours() + 11) % 12 + 1) + ":" + pad(dt.getMinutes());
    }
    function amPm(dt) { return clock24 ? "" : (dt.getHours() < 12 ? loc.amText : loc.pmText) }
    // Hour label of the hourly forecast: "14" or "2 PM"
    function hourLabel(h) { return clock24 ? pad(h) : ((h + 11) % 12 + 1) + " " + (h < 12 ? loc.amText : loc.pmText) }
    // A time from the weather service ("2026-11-11T06:12") in the clock format of the locale
    function serviceTime(s) {
        var dt = parseIso(s);
        return clockText(dt) + (clock24 ? "" : " " + amPm(dt));
    }

    readonly property string timeText: clockText(now)
    readonly property string amPmText: amPm(now)
    readonly property string secondsText: pad(now.getSeconds())
    readonly property string monthShort: upper(loc.standaloneMonthName(now.getMonth(), Locale.ShortFormat)).replace(".", "")
    readonly property string longDate: {
        var source = "dddd, MMMM d, yyyy";
        return formatDate(now, datePattern(Tr.i18nc("@label long date, a Qt date format", "dddd, MMMM d, yyyy"),
                                           source, loc.dateFormat(Locale.LongFormat)));
    }
    // A Qt date pattern without its year (and the text tied to it)
    function withoutYear(pattern) {
        return pattern.replace(/(,?\s*'[^']*')?,?\s*y+(\s*'[^']*'\.?|年|년\s*|\.\s*)?/, "").replace(/^[\s,.]+|[\s,]+$/g, "");
    }
    // Short date of a holiday: weekday, day and month
    function holidayDate(dt) {
        let source = "dddd, MMMM d";
        return formatDate(dt, datePattern(Tr.i18nc("@label date of a holiday, a Qt date format", "dddd, MMMM d"),
                                          source, withoutYear(loc.dateFormat(Locale.LongFormat))));
    }
    function inDays(n) { return Tr.i18ncp("@label a holiday is n days away", "in %1 day", "in %1 days", n) }

    // ---- Current weather ----
    readonly property bool hasWeather: weather !== null && weather.current !== undefined
    readonly property int code: hasWeather ? weather.current.weather_code : -1
    readonly property bool isDay: hasWeather ? weather.current.is_day === 1 : true
    readonly property string tempText: hasWeather ? deg(weather.current.temperature_2m) : "–"
    readonly property string conditionText: !hasPlace ? Tr.i18nc("@info", "No place chosen")
                                          : hasWeather ? WC.text(code, Tr)
                                          : (loading ? Tr.i18nc("@info", "Loading…") : (error || Tr.i18nc("@info", "No data")))
    readonly property string weatherIcon: hasWeather ? WC.icon(code, isDay) : "weather-none-available"
    readonly property string sunText: {
        if (!hasWeather || !weather.daily) return "";
        return Tr.i18nc("@info %1 sunrise time, %2 sunset time", "Sunrise %1 · sunset %2",
                        serviceTime(weather.daily.sunrise[0]), serviceTime(weather.daily.sunset[0]));
    }

    // Next public holiday (today included)
    readonly property var nextHoliday: {
        var today = isoDate(now), best = null;
        for (let k in holidays) {
            if (k >= today && (best === null || k < best)) best = k;
        }
        if (best === null) return null;
        var dt = parseIso(best);
        var t0 = new Date(now.getFullYear(), now.getMonth(), now.getDate());
        return { date: dt, name: holidays[best], days: Math.round((dt - t0) / 86400000) };
    }

    // ---- Timers ----
    Timer {
        interval: 1000; running: d.autoRefresh; repeat: true; triggeredOnStart: true
        onTriggered: {
            var n = new Date();
            if (n.getFullYear() !== d.now.getFullYear()) d.ensureHolidays(n.getFullYear() + 1);
            d.now = n;
        }
    }
    Timer {
        id: refresh
        interval: Math.max(5, d.cfg ? d.cfg.refreshMinutes : 15) * 60 * 1000; running: d.autoRefresh; repeat: true
        onTriggered: {
            d.fetchWeather();
            // A failed holiday request is retried here
            d.ensureHolidays(d.now.getFullYear());
            d.ensureHolidays(d.now.getFullYear() + 1);
        }
    }
    Timer { id: retry; interval: 2 * 60 * 1000; onTriggered: d.fetchWeather() }
    // A new place drops the weather of the old one; the first assignment of a place (from empty) keeps it
    Timer { id: placeChanged; interval: 600; onTriggered: { if (!d.weatherMatchesPlace(d.weather)) d.weather = null; d.fetchWeather() } }

    onPlaceNameChanged: if (autoRefresh) placeChanged.restart()
    onLatitudeChanged: if (autoRefresh) placeChanged.restart()
    onLongitudeChanged: if (autoRefresh) placeChanged.restart()
    // Another country: the holidays fetched for the old one go away. The first value (from an empty
    // setting to the system country) arrives before anything was fetched and keeps what is there.
    onHolidayCountryChanged: {
        if (_holidaysCountry !== "" && _holidaysCountry !== holidayCountry) {
            holidays = {};
            _holidayYears = {};
            _holidaysCountry = "";
        }
        if (!autoRefresh) return;
        ensureHolidays(now.getFullYear());
        ensureHolidays(now.getFullYear() + 1);
    }

    // The last good response is shown while there is no weather yet. Read at start and whenever the
    // place or the cache arrive later (settings pages get their values after they are created).
    function loadCache() {
        if (!hasPlace || weather !== null || cachedJson.length === 0) return;
        var w = null;
        try { w = JSON.parse(cachedJson) } catch (e) { return }
        if (weatherMatchesPlace(w)) weather = w;
    }
    // Which place a response belongs to: an Open-Meteo response carries its own coordinates (the nearest
    // grid point). 0.2° (about 20 km) covers the grid rounding and still tells cities apart. A response
    // without coordinates is accepted.
    function weatherMatchesPlace(w) {
        if (!w) return false;
        if (w.latitude === undefined || w.longitude === undefined) return true;
        return Math.abs(w.latitude - latitude) < 0.2 && Math.abs(w.longitude - longitude) < 0.2;
    }
    onCachedJsonChanged: loadCache()
    onHasPlaceChanged: loadCache()

    Component.onCompleted: {
        loadCache();
        if (!autoRefresh) return;
        fetchWeather();
        ensureHolidays(now.getFullYear());
        ensureHolidays(now.getFullYear() + 1);
    }

    // ---- Network ----
    function fetchWeather() {
        if (!hasPlace) { weather = null; error = ""; return }
        if (loading) return;
        loading = true;
        var url = "https://api.open-meteo.com/v1/forecast"
            + "?latitude=" + latitude.toFixed(4) + "&longitude=" + longitude.toFixed(4)
            + "&current=temperature_2m,apparent_temperature,relative_humidity_2m,wind_speed_10m,weather_code,is_day"
            + "&hourly=temperature_2m,weather_code,is_day,precipitation_probability"
            + "&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max,sunrise,sunset"
            + "&timezone=auto&forecast_days=7&forecast_hours=26";
        Http.get(_requests, url, function (x) {
            d.loading = false;
            if (x.status === 200) {
                try {
                    d.weather = JSON.parse(x.responseText);
                    d.error = "";
                    d.updatedAt = new Date();
                    retry.stop();
                    // The last good response goes to the settings: shown at start without waiting for the network
                    if (d.cfg && d.cfg.cachedWeather !== undefined) d.cfg.cachedWeather = x.responseText;
                    return;
                } catch (e) {
                    d.error = Tr.i18nc("@info", "Could not read the data");
                }
            } else {
                d.error = Tr.i18nc("@info", "No connection");
            }
            retry.start();
        });
    }

    function ensureHolidays(year) {
        var country = holidayCountry;
        if (country === "" || _holidayYears[year]) return;
        _holidayYears[year] = true;
        _holidaysCountry = country;
        Http.get(_requests, "https://date.nager.at/api/v3/PublicHolidays/" + year + "/" + country, function (x) {
            // The answer of a country that is no longer chosen is dropped
            if (country !== d.holidayCountry) return;
            // A country the service does not know stays without holidays; other failures are retried
            if (x.status === 204 || x.status === 400 || x.status === 404) return;
            if (x.status !== 200) { delete d._holidayYears[year]; return; }
            try {
                let list = JSON.parse(x.responseText);
                let h = Object.assign({}, d.holidays);
                for (let i = 0; i < list.length; i++) h[list[i].date] = list[i].localName;
                d.holidays = h;
            } catch (e) {
                delete d._holidayYears[year];
            }
        });
    }
}
