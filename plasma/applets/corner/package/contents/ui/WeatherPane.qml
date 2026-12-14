pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "WeatherCodes.js" as WC
import "TempPalette.js" as TempPalette
import "Surface.js" as Surface

// Hourly strip and 7-day list
Item {
    id: wp
    property var d
    property color fg: Kirigami.Theme.textColor
    property color windowBg: Kirigami.Theme.backgroundColor
    readonly property real s: Kirigami.Units.gridUnit * d.cfg.popupScale / 100
    function a(c, o) { return Qt.rgba(c.r, c.g, c.b, o) }
    readonly property var fgRgb: [fg.r, fg.g, fg.b]
    function soft(o) { return Qt.rgba(fg.r, fg.g, fg.b, Surface.textOpacity(fgRgb, surfaceRgb, o, 4.5)) }

    // Drawn inside a card: colors stay readable on the card's real background
    readonly property var surfaceRgb: Surface.blend(fg, windowBg, Surface.cardTint)
    readonly property color surface: Qt.rgba(surfaceRgb[0], surfaceRgb[1], surfaceRgb[2], 1)
    // The precipitation label is text (4.5:1); the temperature bar is a graphic (3:1)
    readonly property var rainRgb: Surface.readableOn([0x64 / 255, 0xb5 / 255, 0xf6 / 255], surfaceRgb, 4.5)
    readonly property color rainColor: Qt.rgba(rainRgb[0], rainRgb[1], rainRgb[2], 1)
    function barColor(t) {
        var c = Surface.readableOn(TempPalette.tempRgb(t), surfaceRgb, 3);
        return Qt.rgba(c[0], c[1], c[2], 1);
    }

    // A sensible height before the data arrives: the popup must not jump when it does
    implicitHeight: d.hasWeather ? col.implicitHeight : s * 15

    // The next hours after now
    readonly property var hours: {
        if (!d.hasWeather || !d.weather.hourly) return [];
        var h = d.weather.hourly, out = [];
        var nowKey = d.weather.current.time.substr(0, 13);
        var i0 = 0;
        while (i0 < h.time.length && h.time[i0].substr(0, 13) <= nowKey) i0++;
        for (let i = i0; i < h.time.length && out.length < d.cfg.hourCount; i++) {
            out.push({ t: d.hourLabel(+h.time[i].substr(11, 2)), temp: h.temperature_2m[i], code: h.weather_code[i],
                       day: h.is_day[i], p: h.precipitation_probability[i] });
        }
        return out;
    }
    readonly property var days: {
        if (!d.hasWeather || !d.weather.daily) return [];
        var w = d.weather.daily, out = [];
        for (let i = 0; i < w.time.length; i++) {
            let dt = d.parseIso(w.time[i]);
            out.push({ name: i === 0 ? Tr.i18nc("@label forecast day", "Today") : (i === 1 ? Tr.i18nc("@label forecast day", "Tomorrow") : d.dayName(dt, false)),
                       code: w.weather_code[i], lo: w.temperature_2m_min[i], hi: w.temperature_2m_max[i],
                       p: w.precipitation_probability_max[i] });
        }
        return out;
    }
    // Day name column: the design width, wider when a language's longest day name needs it
    // ("Wednesday" is longer than any Turkish day name). Measured in the heavier weight of today's row.
    FontMetrics { id: dayFm; font.pixelSize: wp.s * 0.76; font.weight: Font.DemiBold }
    readonly property real dayNameWidth: {
        // advanceWidth() is a method and adds no binding dependency: the font is read explicitly
        var f = dayFm.font, widest = 0;
        days.forEach(function (x) { widest = Math.max(widest, dayFm.advanceWidth(x.name)) });
        return f ? Math.max(s * 4.2, Math.ceil(widest)) : s * 4.2;
    }
    readonly property real weekLo: days.length ? Math.min.apply(null, days.map(function (x) { return x.lo })) : 0
    readonly property real weekHi: days.length ? Math.max.apply(null, days.map(function (x) { return x.hi })) : 1

    Text {
        anchors.centerIn: parent
        visible: !wp.d.hasWeather
        text: wp.d.loading ? Tr.i18nc("@info", "Loading the weather…") : (wp.d.error || Tr.i18nc("@info", "Could not get the weather"))
        color: wp.soft(0.55)
        font.pixelSize: wp.s * 0.8
    }

    ColumnLayout {
        id: col
        anchors.fill: parent
        visible: wp.d.hasWeather
        spacing: wp.s * 0.3

        Text {
            visible: wp.d.cfg.showHourly
            text: wp.d.upper(Tr.i18nc("@title forecast section", "Hourly"))
            color: wp.soft(0.45)
            font.pixelSize: wp.s * 0.58
            font.weight: Font.DemiBold
            font.letterSpacing: wp.s * 0.06
        }
        Row {
            id: hourRow
            visible: wp.d.cfg.showHourly
            Layout.fillWidth: true
            Repeater {
                model: wp.hours
                Column {
                    id: hourCell
                    required property var modelData
                    width: hourRow.width / Math.max(1, wp.hours.length)
                    spacing: wp.s * 0.15
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: hourCell.modelData.t
                        color: wp.soft(0.55)
                        font.pixelSize: wp.s * 0.66
                        font.features: { "tnum": 1 }
                    }
                    Kirigami.Icon {
                        anchors.horizontalCenter: parent.horizontalCenter
                        source: WC.icon(hourCell.modelData.code, hourCell.modelData.day)
                        width: wp.s * 1.6
                        height: width
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: wp.d.deg(hourCell.modelData.temp)
                        color: wp.fg
                        font.pixelSize: wp.s * 0.78
                        font.weight: Font.DemiBold
                        font.features: { "tnum": 1 }
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: wp.d.percentText(hourCell.modelData.p)
                        color: wp.rainColor
                        opacity: hourCell.modelData.p >= 20 ? 1 : 0
                        font.pixelSize: wp.s * 0.58
                        font.weight: Font.DemiBold
                        font.features: { "tnum": 1 }
                    }
                }
            }
        }

        Rectangle {
            visible: wp.d.cfg.showHourly && wp.d.cfg.showDaily
            Layout.fillWidth: true
            Layout.topMargin: wp.s * 0.2
            Layout.bottomMargin: wp.s * 0.2
            implicitHeight: 1
            color: wp.a(wp.fg, 0.08)
        }

        Text {
            visible: wp.d.cfg.showDaily
            text: wp.d.upper(Tr.i18nc("@title forecast section", "7 days"))
            color: wp.soft(0.45)
            font.pixelSize: wp.s * 0.58
            font.weight: Font.DemiBold
            font.letterSpacing: wp.s * 0.06
        }
        Repeater {
            model: wp.d.cfg.showDaily ? wp.days : []
            RowLayout {
                id: dayRow
                required property var modelData
                required property int index
                Layout.fillWidth: true
                Layout.preferredHeight: wp.s * 1.38
                spacing: wp.s * 0.45

                Text {
                    Layout.preferredWidth: wp.dayNameWidth
                    text: dayRow.modelData.name
                    color: wp.fg
                    font.pixelSize: wp.s * 0.76
                    font.weight: dayRow.index === 0 ? Font.DemiBold : Font.Normal
                    elide: Text.ElideRight
                }
                Kirigami.Icon {
                    source: WC.icon(dayRow.modelData.code, true)
                    Layout.preferredWidth: wp.s * 1.15
                    Layout.preferredHeight: wp.s * 1.15
                }
                Text {
                    Layout.preferredWidth: wp.s * 1.7
                    text: dayRow.modelData.p >= 20 ? wp.d.percentText(dayRow.modelData.p) : ""
                    color: wp.rainColor
                    font.pixelSize: wp.s * 0.62
                    font.weight: Font.DemiBold
                    font.features: { "tnum": 1 }
                }
                Text {
                    Layout.preferredWidth: wp.s * 1.6
                    horizontalAlignment: Text.AlignRight
                    text: wp.d.deg(dayRow.modelData.lo)
                    color: wp.soft(0.5)
                    font.pixelSize: wp.s * 0.76
                    font.features: { "tnum": 1 }
                }
                // The day's low-high bar within the week's range
                Item {
                    Layout.fillWidth: true
                    Layout.preferredHeight: wp.s * 0.3
                    Rectangle {
                        anchors.fill: parent
                        radius: height / 2
                        color: wp.a(wp.fg, 0.09)
                    }
                    Rectangle {
                        id: bar
                        readonly property real span: Math.max(1, wp.weekHi - wp.weekLo)
                        readonly property color c1: wp.barColor(dayRow.modelData.lo)
                        readonly property color c2: wp.barColor(dayRow.modelData.hi)
                        x: parent.width * (dayRow.modelData.lo - wp.weekLo) / span
                        width: Math.max(height, parent.width * (dayRow.modelData.hi - dayRow.modelData.lo) / span)
                        height: parent.height
                        radius: height / 2
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0; color: bar.c1 }
                            GradientStop { position: 1; color: bar.c2 }
                        }
                    }
                }
                Text {
                    Layout.preferredWidth: wp.s * 1.6
                    text: wp.d.deg(dayRow.modelData.hi)
                    color: wp.fg
                    font.pixelSize: wp.s * 0.76
                    font.weight: Font.DemiBold
                    font.features: { "tnum": 1 }
                }
            }
        }
        Item { Layout.fillHeight: true }
    }
}
