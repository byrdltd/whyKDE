import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "Surface.js" as Surface

// Small card on hover: time, date, current weather, next holiday
Item {
    id: tt
    property var d
    readonly property color fg: Kirigami.Theme.textColor
    readonly property real s: Kirigami.Units.gridUnit
    function a(c, o) { return Qt.rgba(c.r, c.g, c.b, o) }
    // Readability: text 4.5:1, graphics 3:1 (Surface.js); the background is the window
    readonly property var fgRgb: [fg.r, fg.g, fg.b]
    readonly property var bgRgb: [Kirigami.Theme.backgroundColor.r, Kirigami.Theme.backgroundColor.g, Kirigami.Theme.backgroundColor.b]
    function soft(o) { return Qt.rgba(fg.r, fg.g, fg.b, Surface.textOpacity(fgRgb, bgRgb, o, 4.5)) }

    implicitWidth: Math.ceil(lay.implicitWidth + s * 1.4)
    implicitHeight: Math.ceil(lay.implicitHeight + s * 1.1)
    Layout.minimumWidth: implicitWidth
    Layout.maximumWidth: implicitWidth
    Layout.minimumHeight: implicitHeight
    Layout.maximumHeight: implicitHeight

    ColumnLayout {
        id: lay
        anchors.centerIn: parent
        spacing: tt.s * 0.45

        RowLayout {
            spacing: tt.s * 0.7
            ColumnLayout {
                spacing: 0
                Text {
                    text: tt.d.timeText + (tt.d.amPmText ? " " + tt.d.amPmText : "")
                    color: tt.fg
                    font.pixelSize: tt.s * 1.75
                    font.weight: Font.Light
                    font.features: { "tnum": 1 }
                }
                Text {
                    text: tt.d.longDate
                    color: tt.soft(0.6)
                    font.pixelSize: tt.s * 0.7
                }
            }
            Rectangle {
                Layout.fillHeight: true
                Layout.topMargin: tt.s * 0.3
                Layout.bottomMargin: tt.s * 0.3
                implicitWidth: 1
                color: tt.a(tt.fg, 0.12)
            }
            RowLayout {
                spacing: tt.s * 0.35
                Kirigami.Icon {
                    source: tt.d.weatherIcon
                    Layout.preferredWidth: tt.s * 2.1
                    Layout.preferredHeight: tt.s * 2.1
                }
                ColumnLayout {
                    spacing: 0
                    Text {
                        text: tt.d.tempText + "  " + tt.d.conditionText
                        color: tt.fg
                        font.pixelSize: tt.s * 0.85
                        font.weight: Font.DemiBold
                        font.features: { "tnum": 1 }
                    }
                    Text {
                        visible: tt.d.hasWeather
                        text: tt.d.hasWeather ? Tr.i18nc("@info", "Feels like %1", tt.d.deg(tt.d.weather.current.apparent_temperature))
                                                + "  ·  " + tt.d.placeName : ""
                        color: tt.soft(0.55)
                        font.pixelSize: tt.s * 0.66
                        font.features: { "tnum": 1 }
                    }
                }
            }
        }

        // Next holiday (only when within 14 days)
        RowLayout {
            readonly property var h: tt.d.cfg.showHolidays ? tt.d.nextHoliday : null
            visible: h !== null && h.days <= 14
            spacing: tt.s * 0.35
            Rectangle {
                implicitWidth: tt.s * 0.3
                implicitHeight: implicitWidth
                radius: width / 2
                color: Kirigami.Theme.negativeTextColor
            }
            Text {
                text: parent.h ? parent.h.name + "  ·  " + (parent.h.days === 0 ? Tr.i18nc("@label the holiday is today", "today") : tt.d.inDays(parent.h.days)) : ""
                color: tt.soft(0.7)
                font.pixelSize: tt.s * 0.66
            }
        }
    }
}
