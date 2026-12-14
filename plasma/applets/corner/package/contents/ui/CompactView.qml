pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// The panel view: items in the configured order (weather, clock, calendar)
Item {
    id: cv
    property var d
    property bool expanded: false
    property bool vertical: false
    signal activated()

    readonly property var cfg: d.cfg
    readonly property color fg: Kirigami.Theme.textColor
    readonly property real k: cfg.scale / 100
    readonly property real textOp: cfg.textOpacity / 100
    readonly property int weight: [Font.Normal, Font.Medium, Font.DemiBold, Font.Bold][Math.max(0, Math.min(3, cfg.fontWeight))]
    // Panel thickness: height when horizontal, width when vertical
    readonly property real u: Math.max(18, Math.min(vertical ? width : height, 56))
    readonly property real gap: u * 0.30 * cfg.spacing / 100
    readonly property real padH: u * 0.28

    // Visible items in the configured order, separators between them
    readonly property var items: {
        var show = { weather: cfg.showWeather, clock: cfg.showClock, calendar: cfg.showCalendar };
        var order = String(cfg.itemOrder).split(",").map(function (s) { return s.trim() });
        ["weather", "clock", "calendar"].forEach(function (n) { if (order.indexOf(n) < 0) order.push(n) });
        var out = [];
        order.forEach(function (n) {
            if (!show[n]) return;
            if (out.length && cfg.showSeparators) out.push("sep");
            out.push(n);
        });
        return out;
    }

    // The thickness direction comes from the panel, never from the content (no binding loop)
    implicitWidth: vertical ? Kirigami.Units.iconSizes.medium : grid.implicitWidth + padH * 2
    implicitHeight: vertical ? grid.implicitHeight + padH * 2 : Kirigami.Units.iconSizes.medium
    Layout.minimumWidth: vertical ? -1 : implicitWidth
    Layout.preferredWidth: vertical ? -1 : implicitWidth
    Layout.maximumWidth: vertical ? -1 : implicitWidth
    Layout.minimumHeight: vertical ? implicitHeight : -1
    Layout.preferredHeight: vertical ? implicitHeight : -1
    Layout.maximumHeight: vertical ? implicitHeight : -1

    Rectangle {
        anchors.fill: parent
        anchors.topMargin: cv.vertical ? 0 : cv.u * 0.06
        anchors.bottomMargin: anchors.topMargin
        anchors.leftMargin: cv.vertical ? cv.u * 0.06 : 0
        anchors.rightMargin: anchors.leftMargin
        radius: Math.min(width, height) * 0.32
        visible: cv.cfg.hoverHighlight || cv.expanded
        color: Qt.rgba(cv.fg.r, cv.fg.g, cv.fg.b,
                       mouse.pressed ? 0.14 : (cv.expanded ? 0.10 : (mouse.containsMouse ? 0.06 : 0)))
        Behavior on color { ColorAnimation { duration: 140 } }
    }

    GridLayout {
        id: grid
        anchors.centerIn: parent
        flow: cv.vertical ? GridLayout.TopToBottom : GridLayout.LeftToRight
        rows: cv.vertical ? -1 : 1
        columns: cv.vertical ? 1 : -1
        rowSpacing: cv.gap * 0.7
        columnSpacing: cv.gap

        Repeater {
            model: cv.items
            Loader {
                required property string modelData
                Layout.alignment: Qt.AlignCenter
                sourceComponent: modelData === "weather" ? (cv.vertical ? weatherColumnC : weatherRowC)
                               : modelData === "clock" ? clockC
                               : modelData === "calendar" ? calendarC : sepC
            }
        }
    }

    // The weather icon and temperature are defined once; side by side when horizontal, stacked when vertical.
    // Horizontal stays a RowLayout: a GridLayout moved the icon by 1 px (pixel comparison).
    // Their look is collected in a plain object. The components do not reference the view object; a
    // reference that empties while the view is destroyed made the bindings read with errors.
    readonly property var weatherLook: ({
        iconVisible: cfg.showWeatherIcon,
        source: d.weatherIcon + (cfg.monoWeatherIcon ? "-symbolic" : ""),
        mono: cfg.monoWeatherIcon,
        fg: fg,
        size: Math.round(Math.min(u * 0.92, u * 0.78 * k)),
        iconOpacity: d.hasWeather ? (cfg.monoWeatherIcon ? textOp : 0.92) : 0.4,
        tempVisible: cfg.showTemperature,
        text: d.tempText,
        textOp: textOp,
        fontSize: Math.min(u * 0.66, u * 0.52 * k),
        weight: weight
    })
    component WeatherIcon: Kirigami.Icon {
        required property var look
        visible: look.iconVisible
        source: look.source
        isMask: look.mono
        color: look.fg
        Layout.preferredWidth: look.size
        Layout.preferredHeight: Layout.preferredWidth
        opacity: look.iconOpacity
    }
    component Temperature: Text {
        required property var look
        visible: look.tempVisible
        text: look.text
        color: look.fg
        opacity: look.textOp
        font.pixelSize: look.fontSize
        font.weight: look.weight
        font.features: { "tnum": 1 }
    }
    Component {
        id: weatherRowC
        RowLayout {
            spacing: cv.u * 0.12
            WeatherIcon { look: cv.weatherLook }
            Temperature { look: cv.weatherLook }
        }
    }
    Component {
        id: weatherColumnC
        ColumnLayout {
            // Side by side did not fit the width of a vertical panel
            spacing: cv.u * 0.04
            WeatherIcon { look: cv.weatherLook; Layout.alignment: Qt.AlignHCenter }
            Temperature { look: cv.weatherLook; Layout.alignment: Qt.AlignHCenter }
        }
    }
    Component {
        id: clockC
        Column {
            id: clock
            // Vertically AM/PM moves to its own line and the time shrinks until it fits the panel width
            readonly property bool stacked: cv.vertical && cv.d.amPmText !== ""
            readonly property real fit: cv.vertical
                ? Math.min(1, (cv.width - cv.padH) / Math.max(1, metrics.advanceWidth))
                : 1
            TextMetrics {
                id: metrics
                text: cv.d.timeText + (cv.cfg.showSeconds ? ":" + cv.d.secondsText : "")
                      + (cv.d.amPmText && !clock.stacked ? " " + cv.d.amPmText : "")
                font.pixelSize: Math.min(cv.u * 0.66, cv.u * 0.52 * cv.k)
                font.weight: cv.weight
            }
            Row {
                anchors.horizontalCenter: clock.stacked ? parent.horizontalCenter : undefined
                Text {
                    id: hm
                    text: cv.d.timeText
                    color: cv.fg
                    opacity: cv.textOp
                    font.pixelSize: Math.min(cv.u * 0.66, cv.u * 0.52 * cv.k) * clock.fit
                    font.weight: cv.weight
                    font.features: { "tnum": 1 }
                }
                Text {
                    visible: cv.cfg.showSeconds
                    anchors.baseline: hm.baseline
                    text: ":" + cv.d.secondsText
                    color: cv.fg
                    opacity: cv.textOp * 0.55
                    font.pixelSize: hm.font.pixelSize * 0.72
                    font.weight: cv.weight
                    font.features: { "tnum": 1 }
                }
                Text {
                    visible: cv.d.amPmText !== "" && !clock.stacked
                    anchors.baseline: hm.baseline
                    text: " " + cv.d.amPmText
                    color: cv.fg
                    opacity: cv.textOp
                    font.pixelSize: hm.font.pixelSize * 0.72
                    font.weight: cv.weight
                }
            }
            Text {
                visible: clock.stacked
                anchors.horizontalCenter: parent.horizontalCenter
                text: cv.d.amPmText
                color: cv.fg
                opacity: cv.textOp
                // Never larger than the time above it
                font.pixelSize: Math.min(Math.min(cv.u * 0.66, cv.u * 0.52 * cv.k) * 0.72, hm.font.pixelSize)
                font.weight: cv.weight
            }
        }
    }
    Component {
        id: calendarC
        Badge {
            size: Math.round(Math.min(cv.u * 0.96, cv.u * 0.86 * cv.k))
            month: cv.d.monthShort
            day: cv.d.now.getDate()
            style: cv.cfg.badgeStyle
            accent: cv.d.accent
            accentStrength: cv.cfg.accentStrength / 100
            fg: cv.fg
            textOpacity: cv.textOp
            weight: cv.weight
        }
    }
    Component {
        id: sepC
        Rectangle {
            implicitWidth: cv.vertical ? cv.u * 0.5 : 1
            implicitHeight: cv.vertical ? 1 : cv.u * 0.46
            color: Qt.rgba(cv.fg.r, cv.fg.g, cv.fg.b, 0.15)
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        onClicked: cv.activated()
    }
}
