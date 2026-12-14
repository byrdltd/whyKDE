pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Card on hover: the exact numbers behind the panel icons (usage first, then temperature;
// for the network download first, then upload)
Item {
    id: tt
    property var d
    readonly property color fg: Kirigami.Theme.textColor
    implicitWidth: grid.implicitWidth + Kirigami.Units.largeSpacing * 2
    implicitHeight: grid.implicitHeight + Kirigami.Units.largeSpacing * 2

    GridLayout {
        id: grid
        anchors.centerIn: parent
        columns: 4
        columnSpacing: Kirigami.Units.largeSpacing
        rowSpacing: Kirigami.Units.smallSpacing

        Repeater {
            model: tt.d.devices
            delegate: Kirigami.Icon {
                required property var modelData
                required property int index
                Layout.row: index
                Layout.column: 0
                implicitWidth: Kirigami.Units.iconSizes.small
                implicitHeight: implicitWidth
                source: Qt.resolvedUrl("../icons/" + modelData.id + ".svg")
                isMask: true
                color: tt.fg
            }
        }
        Repeater {
            model: tt.d.devices
            delegate: Text {
                required property var modelData
                required property int index
                Layout.row: index
                Layout.column: 1
                text: modelData.name
                color: tt.fg
                font.weight: Font.DemiBold
            }
        }
        Repeater {
            model: tt.d.devices
            delegate: Text {
                required property var modelData
                required property int index
                Layout.row: index
                Layout.column: 2
                Layout.alignment: Qt.AlignRight
                text: modelData.kind === "net" ? tt.d.speed(modelData.down) : tt.d.percent(modelData.usage)
                color: tt.fg
                font.weight: Font.DemiBold
                font.features: { "tnum": 1 }
            }
        }
        Repeater {
            model: tt.d.devices
            delegate: Row {
                id: second
                required property var modelData
                required property int index
                readonly property bool isNet: modelData.kind === "net"
                Layout.row: index
                Layout.column: 3
                Layout.alignment: Qt.AlignRight
                spacing: Kirigami.Units.smallSpacing / 2
                Kirigami.Icon {
                    visible: second.isNet
                    anchors.verticalCenter: parent.verticalCenter
                    implicitWidth: Kirigami.Units.iconSizes.small * 0.75
                    implicitHeight: implicitWidth
                    source: Qt.resolvedUrl("../icons/net-up.svg")
                    isMask: true
                    color: tt.fg
                    opacity: 0.75
                }
                Text {
                    text: second.isNet ? tt.d.speed(second.modelData.up) : tt.d.degrees(second.modelData.temp)
                    color: tt.fg
                    opacity: 0.75
                    font.features: { "tnum": 1 }
                }
            }
        }
    }
}
