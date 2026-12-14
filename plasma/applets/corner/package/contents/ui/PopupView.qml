import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "Surface.js" as Surface

// Popup on click: clock and current weather on top, calendar and forecast below
Item {
    id: pv
    property var d
    readonly property color fg: Kirigami.Theme.textColor
    readonly property real s: Kirigami.Units.gridUnit * d.cfg.popupScale / 100
    function a(c, o) { return Qt.rgba(c.r, c.g, c.b, o) }
    // Readability: text 4.5:1, graphics 3:1 (Surface.js); the background is the window
    readonly property var fgRgb: [fg.r, fg.g, fg.b]
    readonly property var bgRgb: [Kirigami.Theme.backgroundColor.r, Kirigami.Theme.backgroundColor.g, Kirigami.Theme.backgroundColor.b]
    function soft(o) { return Qt.rgba(fg.r, fg.g, fg.b, Surface.textOpacity(fgRgb, bgRgb, o, 4.5)) }
    function softGraphic(o) { return Qt.rgba(fg.r, fg.g, fg.b, Surface.textOpacity(fgRgb, bgRgb, o, 3)) }

    // The size comes from the content: the popup follows scale, week numbers and hour count
    readonly property real margin: s * 0.5
    readonly property real cardPad: Math.round(s * 0.8)
    readonly property bool weatherCardVisible: d.cfg.showHourly || d.cfg.showDaily
    // At least this much room per hour in the hourly strip
    readonly property real weatherWidth: Math.ceil(Math.max(s * 21, d.cfg.showHourly ? d.cfg.hourCount * s * 2.0 + s * 0.5 : 0))
    implicitWidth: Math.ceil(lay.implicitWidth + margin * 2)
    implicitHeight: Math.ceil(lay.implicitHeight + margin * 2)

    ColumnLayout {
        id: lay
        anchors.fill: parent
        anchors.margins: pv.margin
        spacing: pv.s * 0.7

        // ---- Top: clock and current weather ----
        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: pv.s * 0.4
            Layout.rightMargin: pv.s * 0.4
            spacing: pv.s

            ColumnLayout {
                spacing: 0
                Row {
                    spacing: pv.s * 0.1
                    Text {
                        id: bigTime
                        text: pv.d.timeText
                        color: pv.fg
                        font.pixelSize: pv.s * 2.9
                        font.weight: Font.Light
                        font.features: { "tnum": 1 }
                    }
                    Text {
                        visible: pv.d.cfg.popupSeconds
                        anchors.baseline: bigTime.baseline
                        text: pv.d.secondsText
                        color: pv.soft(0.4)
                        font.pixelSize: pv.s * 1.15
                        font.weight: Font.Normal
                        font.features: { "tnum": 1 }
                    }
                    Text {
                        visible: pv.d.amPmText !== ""
                        anchors.baseline: bigTime.baseline
                        // Set apart from the seconds so "00" and "PM" do not read as one word
                        leftPadding: pv.d.cfg.popupSeconds ? pv.s * 0.3 : 0
                        text: pv.d.amPmText
                        color: pv.soft(0.65)
                        font.pixelSize: pv.s * 1.15
                    }
                }
                Text {
                    text: pv.d.longDate
                    color: pv.soft(0.65)
                    font.pixelSize: pv.s * 0.82
                }
            }

            Item { Layout.fillWidth: true }

            RowLayout {
                spacing: pv.s * 0.6
                Kirigami.Icon {
                    source: pv.d.weatherIcon
                    Layout.preferredWidth: pv.s * 3.2
                    Layout.preferredHeight: pv.s * 3.2
                }
                Text {
                    text: pv.d.tempText
                    color: pv.fg
                    font.pixelSize: pv.s * 2.9
                    font.weight: Font.Light
                    font.features: { "tnum": 1 }
                }
                ColumnLayout {
                    spacing: pv.s * 0.05
                    Text {
                        text: pv.d.conditionText
                        color: pv.fg
                        font.pixelSize: pv.s * 0.9
                        font.weight: Font.DemiBold
                    }
                    Text {
                        visible: pv.d.hasWeather
                        text: pv.d.hasWeather
                              ? Tr.i18nc("@info", "Feels like %1", pv.d.deg(pv.d.weather.current.apparent_temperature))
                                + "  ·  " + Tr.i18nc("@info", "Humidity %1", pv.d.percentText(pv.d.weather.current.relative_humidity_2m))
                                + "  ·  " + Tr.i18nc("@info", "Wind %1", pv.d.windText(pv.d.weather.current.wind_speed_10m))
                              : ""
                        color: pv.soft(0.6)
                        font.pixelSize: pv.s * 0.68
                        font.features: { "tnum": 1 }
                    }
                    Row {
                        spacing: pv.s * 0.25
                        Kirigami.Icon {
                            source: "mark-location"
                            width: pv.s * 0.7
                            height: width
                            color: pv.softGraphic(0.45)
                            isMask: true
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            text: pv.d.hasPlace ? pv.d.placeName + (pv.d.sunText ? "  ·  " + pv.d.sunText : "")
                                                : Tr.i18nc("@info", "Choose a place in Settings → Location")
                            color: pv.soft(0.45)
                            font.pixelSize: pv.s * 0.64
                            font.features: { "tnum": 1 }
                        }
                    }
                }
            }
        }

        // ---- Bottom: calendar and forecast ----
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: pv.s * 0.6

            Card {
                Layout.fillHeight: true
                Layout.preferredWidth: cal.implicitWidth + pv.cardPad * 2
                Layout.minimumWidth: Layout.preferredWidth
                implicitHeight: cal.implicitHeight + pv.cardPad * 2
                CalendarPane {
                    id: cal
                    anchors.fill: parent
                    anchors.margins: pv.cardPad
                    d: pv.d
                }
            }
            Card {
                visible: pv.weatherCardVisible
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredWidth: pv.weatherWidth + pv.cardPad * 2
                Layout.minimumWidth: Layout.preferredWidth
                implicitHeight: wpane.implicitHeight + pv.cardPad * 2
                WeatherPane {
                    id: wpane
                    anchors.fill: parent
                    anchors.margins: pv.cardPad
                    d: pv.d
                }
            }
        }
    }
}
