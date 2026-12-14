.pragma library

// WMO weather code -> description and Breeze icon name.
// In an icon name "@" becomes the day/night suffix "" / "-night", "#" becomes "-day" / "-night".

var icons = {
    0: "weather-clear@", 1: "weather-few-clouds@", 2: "weather-clouds@", 3: "weather-many-clouds",
    45: "weather-fog", 48: "weather-fog",
    51: "weather-showers-scattered#", 53: "weather-showers-scattered#", 55: "weather-showers-scattered#",
    56: "weather-freezing-scattered-rain", 57: "weather-freezing-scattered-rain",
    61: "weather-showers-scattered#", 63: "weather-showers#", 65: "weather-showers#",
    66: "weather-freezing-rain", 67: "weather-freezing-rain",
    71: "weather-snow-scattered#", 73: "weather-snow", 75: "weather-snow", 77: "weather-snow-scattered#",
    80: "weather-showers-scattered#", 81: "weather-showers#", 82: "weather-showers#",
    85: "weather-snow-scattered#", 86: "weather-snow",
    95: "weather-storm#", 96: "weather-hail", 99: "weather-hail"
};

// tr: the widget's translation context (Tr). Every string is written out so that the
// message extractor finds it.
function text(code, tr) {
    switch (code) {
    case 0: return tr.i18nc("@info weather", "Clear");
    case 1: return tr.i18nc("@info weather", "Mostly clear");
    case 2: return tr.i18nc("@info weather", "Partly cloudy");
    case 3: return tr.i18nc("@info weather", "Overcast");
    case 45: return tr.i18nc("@info weather", "Fog");
    case 48: return tr.i18nc("@info weather", "Rime fog");
    case 51: return tr.i18nc("@info weather", "Light drizzle");
    case 53: return tr.i18nc("@info weather", "Drizzle");
    case 55: return tr.i18nc("@info weather", "Dense drizzle");
    case 56: return tr.i18nc("@info weather", "Freezing drizzle");
    case 57: return tr.i18nc("@info weather", "Dense freezing drizzle");
    case 61: return tr.i18nc("@info weather", "Light rain");
    case 63: return tr.i18nc("@info weather", "Rain");
    case 65: return tr.i18nc("@info weather", "Heavy rain");
    case 66: return tr.i18nc("@info weather", "Freezing rain");
    case 67: return tr.i18nc("@info weather", "Heavy freezing rain");
    case 71: return tr.i18nc("@info weather", "Light snow");
    case 73: return tr.i18nc("@info weather", "Snow");
    case 75: return tr.i18nc("@info weather", "Heavy snow");
    case 77: return tr.i18nc("@info weather", "Snow grains");
    case 80: return tr.i18nc("@info weather", "Light showers");
    case 81: return tr.i18nc("@info weather", "Showers");
    case 82: return tr.i18nc("@info weather", "Violent showers");
    case 85: return tr.i18nc("@info weather", "Light snow showers");
    case 86: return tr.i18nc("@info weather", "Snow showers");
    case 95: return tr.i18nc("@info weather", "Thunderstorm");
    case 96: return tr.i18nc("@info weather", "Thunderstorm with hail");
    case 99: return tr.i18nc("@info weather", "Severe thunderstorm with hail");
    }
    return tr.i18nc("@info weather", "Unknown");
}

function icon(code, isDay) {
    var name = icons[code] || "weather-none-available";
    var day = (isDay === undefined) ? true : !!isDay;
    name = name.replace("@", day ? "" : "-night");
    name = name.replace("#", day ? "-day" : "-night");
    return name;
}
