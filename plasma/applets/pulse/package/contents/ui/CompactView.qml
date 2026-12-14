pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "Colors.js" as Colors
import "Surface.js" as Surface

// The panel view: a filling icon per device (fill = usage, color = temperature) and the usage percentage;
// for the network an arrow, the speed and a secondary unit (like Corner's seconds: same baseline, 0.72 size, fainter).
// Measures follow Corner: icon = u × 0.78, number = u × 0.52, item gap = u × 0.30, icon-number = u × 0.12.
Item {
    id: cv
    property var d
    property bool vertical: false
    property bool expanded: false
    signal activated()

    readonly property var cfg: d.cfg
    readonly property color fg: Kirigami.Theme.textColor
    readonly property var bgRgb: [Kirigami.Theme.backgroundColor.r, Kirigami.Theme.backgroundColor.g, Kirigami.Theme.backgroundColor.b]
    readonly property real k: cfg.scale / 100
    readonly property real textOp: cfg.textOpacity / 100
    readonly property int weight: [Font.Normal, Font.Medium, Font.DemiBold, Font.Bold][Math.max(0, Math.min(3, cfg.fontWeight))]
    // Panel thickness: height when horizontal, width when vertical
    readonly property real u: Math.max(18, Math.min(vertical ? width : height, 56))
    readonly property real gap: u * 0.30 * cfg.spacing / 100
    readonly property real padH: u * 0.28
    readonly property real iconSize: Math.round(Math.min(u * 0.92, u * 0.78 * k))
    readonly property real fontSize: Math.min(u * 0.66, u * 0.52 * k)
    // Room for a two-digit percentage is reserved: from 10% to 99% the panel does not shift and only
    // 100% grows by one digit; reserving room for "100%" left two empty digits at low values
    readonly property real numberWidth: Math.ceil(widest.advanceWidth)
    TextMetrics { id: widest; text: cv.d.percent(88); font.pixelSize: cv.fontSize; font.weight: cv.weight; font.features: { "tnum": 1 } }
    // Network speed: room for the widest three-digit number ("88.8") and the widest unit; the panel does not shift as the speed changes
    readonly property real rateWidth: Math.ceil(rateMetrics.advanceWidth)
    TextMetrics { id: rateMetrics; text: cv.d.fixed(88.8, 1); font.pixelSize: cv.fontSize; font.weight: cv.weight; font.features: { "tnum": 1 } }
    readonly property real unitSize: fontSize * 0.72
    FontMetrics { id: unitMetrics; font.pixelSize: cv.unitSize; font.weight: cv.weight }
    // advanceWidth() is a method and adds no binding dependency: the font is read explicitly so a size change updates it
    readonly property real unitWidth: {
        var font = unitMetrics.font, units = cfg.netUnit === 1 ? d.bitRates : d.byteRates, w = 0;
        units.forEach(function (u) { w = Math.max(w, unitMetrics.advanceWidth(u)) });
        return Math.ceil(w);
    }

    implicitWidth: vertical ? Kirigami.Units.iconSizes.medium : grid.implicitWidth + padH * 2
    implicitHeight: vertical ? grid.implicitHeight + padH * 2 : Kirigami.Units.iconSizes.medium
    Layout.minimumWidth: vertical ? -1 : implicitWidth
    Layout.preferredWidth: vertical ? -1 : implicitWidth
    Layout.maximumWidth: vertical ? -1 : implicitWidth
    Layout.minimumHeight: vertical ? implicitHeight : -1
    Layout.preferredHeight: vertical ? implicitHeight : -1
    Layout.maximumHeight: vertical ? implicitHeight : -1

    readonly property var fgRgb: [fg.r, fg.g, fg.b]
    // Opacities of the background highlight; text and icon colors stay readable on the darkest (pressed) one too,
    // so nothing changes color on hover
    readonly property real hoverTint: 0.06
    readonly property real openTint: 0.10
    readonly property real pressTint: 0.14
    readonly property var surfaceRgb: Surface.mix(fgRgb, bgRgb, pressTint)
    function readable(o) { return Math.max(Surface.textOpacity(fgRgb, bgRgb, o, 4.5), Surface.textOpacity(fgRgb, surfaceRgb, o, 4.5)) }
    function color(dev) {
        if (isNaN(dev.temp)) return fg;
        var c = Colors.tempRgb(dev.temp, dev.cool, dev.hot, surfaceRgb);
        return Qt.rgba(c[0], c[1], c[2], 1);
    }

    // Devices with separators between them. When the network upload is on it is its own cell right after
    // the download (the same item: no separator between them).
    readonly property var items: {
        var out = [];
        d.devices.forEach(function (dev, i) {
            if (i && cfg.showSeparators) out.push(null);
            if (dev.kind === "net") {
                out.push({ id: "net", kind: "net", speed: dev.down, ready: dev.ready });
                if (cfg.netShowUpload) out.push({ id: "net-up", kind: "net", speed: dev.up, ready: dev.ready });
            } else {
                out.push(dev);
            }
        });
        return out;
    }

    // Background highlight on hover and while the popup is open (same measures and opacity as Corner)
    Rectangle {
        anchors.fill: parent
        anchors.topMargin: cv.vertical ? 0 : cv.u * 0.06
        anchors.bottomMargin: anchors.topMargin
        anchors.leftMargin: cv.vertical ? cv.u * 0.06 : 0
        anchors.rightMargin: anchors.leftMargin
        radius: Math.min(width, height) * 0.32
        visible: cv.cfg.hoverHighlight || cv.expanded
        color: Qt.rgba(cv.fg.r, cv.fg.g, cv.fg.b,
                       mouse.pressed ? cv.pressTint : (cv.expanded ? cv.openTint : (mouse.containsMouse ? cv.hoverTint : 0)))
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
            // A cell is either a separator (null) or a device; icon and number side by side when horizontal, stacked when vertical
            Item {
                id: cell
                required property var modelData
                readonly property bool isSeparator: modelData === null
                readonly property var dev: modelData === null ? cv.noDevice : modelData
                readonly property bool isNet: dev.kind === "net"
                readonly property var rate: isNet ? cv.d.speedParts(dev.speed) : ["", ""]
                Layout.alignment: Qt.AlignCenter
                implicitWidth: isSeparator ? separator.width : body.implicitWidth
                implicitHeight: isSeparator ? separator.height : body.implicitHeight

                Rectangle {
                    id: separator
                    visible: cell.isSeparator
                    anchors.centerIn: parent
                    width: cv.vertical ? cv.u * 0.5 : 1
                    height: cv.vertical ? 1 : cv.u * 0.46
                    color: Qt.rgba(cv.fg.r, cv.fg.g, cv.fg.b, 0.15)
                }
                GridLayout {
                    id: body
                    visible: !cell.isSeparator
                    anchors.centerIn: parent
                    columns: cv.vertical ? 1 : 3
                    columnSpacing: cv.u * 0.12
                    rowSpacing: cv.u * 0.04
                    // Filling icon: a faint layer below, a colored layer on top clipped to the usage ratio.
                    // Values bind by id here: no object reference is left to empty while the view is destroyed.
                    Item {
                        id: icon
                        visible: !cell.isNet
                        readonly property url source: Qt.resolvedUrl("../icons/" + cell.dev.id + ".svg")
                        Layout.alignment: Qt.AlignCenter
                        implicitWidth: cv.iconSize
                        implicitHeight: cv.iconSize
                        Kirigami.Icon {
                            anchors.fill: parent
                            source: icon.source
                            isMask: true
                            color: cv.fg
                            // Empty part: an opacity above 3:1 on both themes (measured: dark 5.62, light 3.43)
                            opacity: cell.dev.ready ? 0.55 : 0.30
                        }
                        Item {
                            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                            height: isNaN(cell.dev.usage) ? 0 : parent.height * cell.dev.usage / 100
                            clip: true
                            Kirigami.Icon {
                                anchors.bottom: parent.bottom
                                width: cv.iconSize
                                height: cv.iconSize
                                source: icon.source
                                isMask: true
                                color: cv.color(cell.dev)
                            }
                        }
                    }
                    // Network arrow: does not fill; its empty part has the same opacity as the devices' faint layer
                    Kirigami.Icon {
                        visible: cell.isNet
                        Layout.alignment: Qt.AlignCenter
                        implicitWidth: cv.iconSize
                        implicitHeight: cv.iconSize
                        source: Qt.resolvedUrl("../icons/" + cell.dev.id + ".svg")
                        isMask: true
                        color: cv.fg
                        opacity: cell.dev.ready ? Math.max(0.55, cv.textOp) : 0.30
                    }
                    Text {
                        id: number
                        // Vertically number and unit shrink until they fit the panel width
                        readonly property real fit: cv.vertical
                            ? Math.min(1, (cv.width - cv.padH) / Math.max(1, cell.isNet ? cv.rateWidth : cv.numberWidth)) : 1
                        // Network: number and unit on the same baseline; devices: centered with the icon
                        Layout.alignment: (cv.vertical || !cell.isNet) ? Qt.AlignCenter : (Qt.AlignLeft | Qt.AlignBaseline)
                        Layout.minimumWidth: cv.vertical ? -1 : (cell.isNet ? cv.rateWidth : cv.numberWidth)
                        horizontalAlignment: cv.vertical ? Text.AlignHCenter : (cell.isNet ? Text.AlignRight : Text.AlignLeft)
                        text: cell.isNet ? cell.rate[0] : cv.d.percent(cell.dev.usage)
                        color: cv.fg
                        // Fainter while loading, but never below the readable threshold (4.5:1)
                        opacity: cv.readable(cell.dev.ready ? cv.textOp : cv.textOp * 0.5)
                        font.pixelSize: cv.fontSize * fit
                        font.weight: cv.weight
                        font.features: { "tnum": 1 }
                    }
                    Text {
                        visible: cell.isNet
                        readonly property real fit: cv.vertical ? Math.min(1, (cv.width - cv.padH) / Math.max(1, cv.unitWidth)) : 1
                        Layout.alignment: cv.vertical ? Qt.AlignCenter : (Qt.AlignLeft | Qt.AlignBaseline)
                        Layout.minimumWidth: cv.vertical ? -1 : cv.unitWidth
                        horizontalAlignment: cv.vertical ? Text.AlignHCenter : Text.AlignLeft
                        text: cell.rate[1]
                        color: cv.fg
                        // Secondary: a little fainter than the text, still not below the readable threshold (4.5:1)
                        opacity: cv.readable(cv.textOp * 0.55)
                        font.pixelSize: cv.unitSize * fit
                        font.weight: cv.weight
                    }
                }
            }
        }
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        onClicked: cv.activated()
    }

    readonly property var noDevice: ({ id: "cpu", kind: "device", name: "", usage: NaN, temp: NaN, cool: 0, hot: 1, ready: false })
}
