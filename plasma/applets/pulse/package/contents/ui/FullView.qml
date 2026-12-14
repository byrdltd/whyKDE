pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import org.kde.kirigami as Kirigami
import "Colors.js" as Colors
import "Surface.js" as Surface

// The popup: one card per device. The header has the name, usage (large) and temperature; below it the
// usage curve of the last 2 minutes (colored by temperature), details at the bottom.
// On the network card the large number is the download and the secondary one the upload; the curve is the download (accent color).
Item {
    id: fv
    property var d

    readonly property real k: d.cfg ? d.cfg.popupScale / 100 : 1
    readonly property real s: Kirigami.Units.gridUnit * k
    // Texts that use the theme's font size grow with the scale too
    readonly property real basePoints: Kirigami.Theme.defaultFont.pointSize * k
    readonly property color fg: Kirigami.Theme.textColor
    readonly property var fgRgb: [fg.r, fg.g, fg.b]
    // Texts sit on the card: the background is the card tint over the window background (same math as Card)
    readonly property var cardRgb: Surface.mix(fgRgb, [Kirigami.Theme.backgroundColor.r, Kirigami.Theme.backgroundColor.g,
                                                       Kirigami.Theme.backgroundColor.b], Surface.cardTint)
    function soft(o) { return Qt.rgba(fg.r, fg.g, fg.b, Surface.textOpacity(fgRgb, cardRgb, o, 4.5)) }
    function tempColor(dev, min) {
        if (isNaN(dev.temp)) return fg;
        var c = Colors.tempRgb(dev.temp, dev.cool, dev.hot, cardRgb, min);
        return Qt.rgba(c[0], c[1], c[2], 1);
    }
    // The network has no temperature: the curve is in the accent color, pulled to the graphics threshold (3:1) on the card
    readonly property color netColor: {
        var h = Kirigami.Theme.highlightColor, c = Surface.readableOn([h.r, h.g, h.b], cardRgb, 3);
        return Qt.rgba(c[0], c[1], c[2], 1);
    }
    function curveColor(dev) { return dev.kind === "net" ? netColor : tempColor(dev, 3) }

    readonly property real margin: s * 0.5
    implicitWidth: Math.ceil(s * 21 + margin * 2)
    implicitHeight: Math.ceil(lay.implicitHeight + margin * 2)

    // Usage curve: right-aligned over the full history width; empty on the left while history builds up
    component Curve: Item {
        id: curve
        required property var values
        required property int capacity
        required property color stroke
        readonly property var points: {
            var p = [], n = values.length;
            for (let i = 0; i < n; i++)
                p.push(Qt.point(width * (1 - (n - 1 - i) / (capacity - 1)), height * (1 - values[i] / 100)));
            return p;
        }
        Shape {
            anchors.fill: parent
            visible: curve.points.length > 1
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeWidth: 0
                strokeColor: "transparent"
                fillColor: Qt.rgba(curve.stroke.r, curve.stroke.g, curve.stroke.b, 0.18)
                startX: curve.points.length ? curve.points[0].x : 0
                startY: curve.height
                PathPolyline {
                    path: curve.points.concat([Qt.point(curve.width, curve.height),
                                               Qt.point(curve.points.length ? curve.points[0].x : 0, curve.height)])
                }
            }
            ShapePath {
                strokeWidth: 1.6
                strokeColor: curve.stroke
                fillColor: "transparent"
                joinStyle: ShapePath.RoundJoin
                capStyle: ShapePath.RoundCap
                PathPolyline { path: curve.points }
            }
        }
    }

    ColumnLayout {
        id: lay
        anchors.fill: parent
        anchors.margins: fv.margin
        spacing: fv.s * 0.5

        Repeater {
            model: fv.d.devices
            delegate: Rectangle {
                id: card
                required property var modelData
                readonly property var dev: modelData
                readonly property bool isNet: dev.kind === "net"
                Layout.fillWidth: true
                implicitHeight: inner.implicitHeight + fv.s * 1.4
                radius: fv.s * 0.7
                color: Qt.rgba(fv.fg.r, fv.fg.g, fv.fg.b, Surface.cardTint)
                border.width: 1
                border.color: Qt.rgba(fv.fg.r, fv.fg.g, fv.fg.b, 0.07)

                ColumnLayout {
                    id: inner
                    anchors.fill: parent
                    anchors.margins: fv.s * 0.7
                    spacing: fv.s * 0.35

                    RowLayout {
                        spacing: fv.s * 0.45
                        Kirigami.Icon {
                            Layout.preferredWidth: fv.s * 1.1
                            Layout.preferredHeight: fv.s * 1.1
                            source: Qt.resolvedUrl("../icons/" + card.dev.id + ".svg")
                            isMask: true
                            color: fv.fg
                        }
                        Text {
                            Layout.fillWidth: true
                            text: card.dev.name
                            color: fv.fg
                            font.pointSize: fv.basePoints
                            font.weight: Font.DemiBold
                            elide: Text.ElideRight
                        }
                        // Temperature is secondary: small, colored by temperature. On the network the upload takes its place.
                        Kirigami.Icon {
                            visible: card.isNet
                            Layout.preferredWidth: fv.s * 0.75
                            Layout.preferredHeight: fv.s * 0.75
                            source: Qt.resolvedUrl("../icons/net-up.svg")
                            isMask: true
                            color: fv.soft(0.75)
                        }
                        Text {
                            text: card.isNet ? fv.d.speed(card.dev.up) : fv.d.degrees(card.dev.temp)
                            color: card.isNet ? fv.soft(0.75) : fv.tempColor(card.dev, 4.5)
                            font.pointSize: fv.basePoints
                            font.weight: Font.DemiBold
                            font.features: { "tnum": 1 }
                        }
                        Text {
                            id: big
                            readonly property var rate: card.isNet ? fv.d.speedParts(card.dev.down) : ["", ""]
                            Layout.alignment: card.isNet ? Qt.AlignBaseline : Qt.AlignVCenter
                            text: card.isNet ? rate[0] : fv.d.percent(card.dev.usage)
                            color: fv.fg
                            font.pixelSize: fv.s * 1.15
                            font.weight: Font.DemiBold
                            font.features: { "tnum": 1 }
                        }
                        // On the network the unit is secondary: small and faint as on the panel, on the same baseline as the number
                        Text {
                            visible: card.isNet && big.rate[1] !== ""
                            Layout.alignment: Qt.AlignBaseline
                            text: big.rate[1]
                            color: fv.soft(0.6)
                            font.pixelSize: fv.s * 0.8
                            font.weight: Font.DemiBold
                        }
                    }

                    Item {
                        visible: fv.d.cfg.showCurves
                        Layout.fillWidth: true
                        Layout.preferredHeight: fv.s * 2.2
                        // Baseline: the curve's place shows even while history builds up
                        Rectangle {
                            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                            height: 1
                            color: Qt.rgba(fv.fg.r, fv.fg.g, fv.fg.b, 0.10)
                        }
                        Curve {
                            anchors.fill: parent
                            values: card.dev.history
                            capacity: fv.d.historySize
                            stroke: fv.curveColor(card.dev)
                        }
                        Text {
                            anchors.centerIn: parent
                            visible: !card.dev.ready
                            text: Tr.i18nc("@info", "Measuring…")
                            color: fv.soft(0.55)
                            font.pixelSize: fv.s * 0.7
                        }
                    }

                    Flow {
                        visible: fv.d.cfg.showDetails
                        Layout.fillWidth: true
                        spacing: fv.s * 0.8
                        Repeater {
                            model: card.dev.details
                            delegate: Row {
                                id: detail
                                required property var modelData
                                spacing: fv.s * 0.3
                                Text {
                                    text: detail.modelData[0]
                                    color: fv.soft(0.55)
                                    font.pixelSize: fv.s * 0.7
                                }
                                Text {
                                    text: detail.modelData[1]
                                    color: fv.fg
                                    font.pixelSize: fv.s * 0.7
                                    font.features: { "tnum": 1 }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
