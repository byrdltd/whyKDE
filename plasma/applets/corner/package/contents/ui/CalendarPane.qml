pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "Surface.js" as Surface

// Month calendar: starts on the locale's first weekday, today highlighted, public holidays marked
Item {
    id: cp
    property var d
    readonly property color fg: Kirigami.Theme.textColor
    readonly property color accent: Qt.rgba(d.accent.r, d.accent.g, d.accent.b, d.cfg.accentStrength / 100)
    readonly property color holiday: Kirigami.Theme.negativeTextColor
    property color windowBg: Kirigami.Theme.backgroundColor
    // Drawn inside a card: colors stay readable on the card's real background
    readonly property var surfaceRgb: Surface.blend(fg, windowBg, Surface.cardTint)
    readonly property var fgRgb: [fg.r, fg.g, fg.b]
    function textOpacity(o) { return Surface.textOpacity(fgRgb, surfaceRgb, o, 4.5) }
    function soft(o) { return Qt.rgba(fg.r, fg.g, fg.b, textOpacity(o)) }
    readonly property var holidayRgb: Surface.readableOn([holiday.r, holiday.g, holiday.b], surfaceRgb, 4.5)
    readonly property color holidayText: Qt.rgba(holidayRgb[0], holidayRgb[1], holidayRgb[2], 1)
    // Today's badge darkens until the white digit passes 4.5:1 on it
    readonly property var todayRgb: Surface.readableOn(Surface.blend(accent, Qt.rgba(surfaceRgb[0], surfaceRgb[1], surfaceRgb[2], 1), accent.a), [1, 1, 1], 4.5)
    readonly property color todayColor: Qt.rgba(todayRgb[0], todayRgb[1], todayRgb[2], 1)
    readonly property real s: Kirigami.Units.gridUnit * d.cfg.popupScale / 100

    property int viewYear: d.now.getFullYear()
    property int viewMonth: d.now.getMonth()
    property string hoveredKey: ""
    readonly property bool isCurrent: viewYear === d.now.getFullYear() && viewMonth === d.now.getMonth()
    readonly property real cell: s * 1.9

    readonly property real wk: d.cfg.showWeekNumbers ? cell * 0.8 : 0
    // First weekday and weekend come from the locale (0 Sunday … 6 Saturday)
    readonly property int firstDay: d.loc.firstDayOfWeek % 7
    function weekend(dow) { return d.loc.weekDays.map(function (x) { return x % 7 }).indexOf(dow) < 0 }
    implicitWidth: cell * 7 + wk
    implicitHeight: col.implicitHeight

    onViewYearChanged: d.ensureHolidays(viewYear)

    function shift(n) {
        var m = viewMonth + n, y = viewYear;
        while (m < 0) { m += 12; y--; }
        while (m > 11) { m -= 12; y++; }
        viewYear = y;
        viewMonth = m;
    }
    function goToday() { viewYear = d.now.getFullYear(); viewMonth = d.now.getMonth(); }
    function a(c, o) { return Qt.rgba(c.r, c.g, c.b, o) }

    ColumnLayout {
        id: col
        anchors.fill: parent
        spacing: cp.s * 0.35

        RowLayout {
            Layout.fillWidth: true
            spacing: cp.s * 0.2
            Text {
                text: cp.d.monthName(cp.viewMonth)
                color: cp.fg
                font.pixelSize: cp.s * 1.0
                font.weight: Font.DemiBold
            }
            Text {
                text: cp.viewYear
                color: cp.soft(0.5)
                font.pixelSize: cp.s * 1.0
                font.features: { "tnum": 1 }
            }
            Item { Layout.fillWidth: true }
            NavButton { label: Tr.i18nc("@action:button go to the current month", "Today"); visible: !cp.isCurrent; onClicked: cp.goToday() }
            NavButton { iconName: "go-previous"; onClicked: cp.shift(-1) }
            NavButton { iconName: "go-next"; onClicked: cp.shift(1) }
        }

        // Weekday names
        Row {
            Layout.topMargin: cp.s * 0.2
            Item { width: cp.wk; height: 1 }
            Repeater {
                model: 7
                Text {
                    required property int index
                    width: cp.cell
                    horizontalAlignment: Text.AlignHCenter
                    readonly property int dow: (cp.firstDay + index) % 7
                    text: cp.d.loc.dayName(dow, Locale.ShortFormat)
                    color: cp.soft(cp.weekend(dow) ? 0.38 : 0.5)
                    font.pixelSize: cp.s * 0.62
                    font.weight: Font.DemiBold
                }
            }
        }

        Row {
        Column {                        // week numbers
            visible: cp.wk > 0
            Repeater {
                model: 6
                Text {
                    required property int index
                    width: cp.wk
                    height: cp.cell * 0.86
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    // The ISO week of the row: its fourth cell lies in it whatever the first weekday is
                    text: cp.d.isoWeek(new Date(cp.viewYear, cp.viewMonth, 1 - grid.offset + index * 7 + 3))
                    color: cp.soft(0.32)
                    font.pixelSize: cp.s * 0.6
                    font.features: { "tnum": 1 }
                }
            }
        }
        Grid {
            id: grid
            columns: 7
            readonly property date first: new Date(cp.viewYear, cp.viewMonth, 1)
            readonly property int offset: (first.getDay() - cp.firstDay + 7) % 7

            Repeater {
                model: 42
                Item {
                    id: c
                    required property int index
                    readonly property date dt: new Date(cp.viewYear, cp.viewMonth, 1 - grid.offset + index)
                    readonly property string key: cp.d.isoDate(dt)
                    readonly property bool inMonth: dt.getMonth() === cp.viewMonth
                    readonly property bool today: key === cp.d.isoDate(cp.d.now)
                    readonly property bool isHoliday: cp.d.cfg.showHolidays && cp.d.holidays[key] !== undefined
                    readonly property bool weekend: cp.weekend(dt.getDay())
                    width: cp.cell
                    height: cp.cell * 0.86

                    Rectangle {
                        anchors.centerIn: parent
                        width: cp.cell * 0.8
                        height: width * 0.86
                        radius: width * 0.3
                        color: c.today ? cp.todayColor
                             : (cm.containsMouse ? cp.a(cp.fg, 0.08) : "transparent")
                        Behavior on color { ColorAnimation { duration: 110 } }
                    }
                    Text {
                        anchors.centerIn: parent
                        anchors.verticalCenterOffset: c.isHoliday && !c.today ? -cp.s * 0.12 : 0
                        text: c.dt.getDate()
                        // A day of another month looks disabled and is exempt from the readability check
                        objectName: c.inMonth || c.today ? "" : "inactive"
                        color: c.today ? "#ffffff"
                             : (c.isHoliday ? cp.holidayText : cp.fg)
                        opacity: c.today || c.isHoliday ? 1 : (!c.inMonth ? 0.22 : cp.textOpacity(c.weekend ? 0.6 : 0.92))
                        font.pixelSize: cp.s * 0.78
                        font.weight: c.today || c.isHoliday ? Font.DemiBold : Font.Normal
                        font.features: { "tnum": 1 }
                    }
                    Rectangle {
                        visible: c.isHoliday
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: cp.cell * 0.1
                        width: cp.s * 0.22
                        height: width
                        radius: width / 2
                        color: c.today ? "#ffffff" : cp.holiday
                        opacity: c.inMonth ? 1 : 0.35
                    }
                    MouseArea {
                        id: cm
                        anchors.fill: parent
                        hoverEnabled: true
                        onContainsMouseChanged: {
                            if (containsMouse) cp.hoveredKey = c.key;
                            else if (cp.hoveredKey === c.key) cp.hoveredKey = "";
                        }
                    }
                }
            }
            WheelHandler {
                onWheel: function (ev) { cp.shift(ev.angleDelta.y > 0 ? -1 : 1) }
            }
        }
        }

        Item { Layout.fillHeight: true }

        // Bottom line: the hovered holiday or the next one
        RowLayout {
            id: foot
            Layout.fillWidth: true
            spacing: cp.s * 0.4
            readonly property var info: {
                if (cp.hoveredKey !== "" && cp.d.holidays[cp.hoveredKey] !== undefined) {
                    let dt = cp.d.parseIso(cp.hoveredKey);
                    return { title: cp.d.holidays[cp.hoveredKey],
                             sub: cp.d.holidayDate(dt) };
                }
                var n = cp.d.nextHoliday;
                if (!n) return null;
                return { title: n.name,
                         sub: n.days === 0 ? Tr.i18nc("@label the holiday is today", "Today")
                                            : cp.d.holidayDate(n.date) + " · " + cp.d.inDays(n.days) };
            }
            visible: info !== null && cp.d.cfg.showHolidays
            Rectangle {
                Layout.preferredWidth: cp.s * 0.3; Layout.preferredHeight: cp.s * 0.3; radius: width / 2
                color: cp.holiday
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                Text {
                    Layout.fillWidth: true
                    text: foot.info ? foot.info.title : ""
                    color: cp.fg
                    elide: Text.ElideRight
                    font.pixelSize: cp.s * 0.72
                    font.weight: Font.DemiBold
                }
                Text {
                    Layout.fillWidth: true
                    text: foot.info ? foot.info.sub : ""
                    color: cp.soft(0.55)
                    elide: Text.ElideRight
                    font.pixelSize: cp.s * 0.64
                }
            }
        }
    }
}
