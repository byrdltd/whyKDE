pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Panel items: each one is a card that can be switched on and off and moved left or right. The small
// sample in the middle of a card is built from the `sample` component, whose `itemId` gets the card's id.
// Order and visibility live in the page: a card only reports the request.
SettingsSection {
    id: chips
    property var order: []                  // ["weather", "clock", …]
    property var names: ({})                // id -> display name
    property var shown: ({})                // id -> shown or not
    property Component sample
    signal toggled(string itemId, bool on)
    signal moved(int index, int dir)

    readonly property int visibleCount: order.filter(function (n) { return chips.shown[n] }).length

    title: Tr.i18nc("@title:group panel items", "Items")
    subtitle: Tr.i18nc("@label order of panel items", "Left to right")

    RowLayout {
        Layout.fillWidth: true
        Layout.margins: Kirigami.Units.largeSpacing
        spacing: Kirigami.Units.largeSpacing
        Repeater {
            model: chips.order
            Rectangle {
                id: chip
                required property string modelData
                required property int index
                readonly property bool on: !!chips.shown[modelData]
                readonly property color fg: Kirigami.Theme.textColor
                readonly property color hl: Kirigami.Theme.highlightColor
                Layout.fillWidth: true
                implicitHeight: chipCol.implicitHeight + Kirigami.Units.largeSpacing * 2
                radius: Kirigami.Units.cornerRadius * 2
                color: on ? Qt.rgba(hl.r, hl.g, hl.b, 0.10) : Qt.rgba(fg.r, fg.g, fg.b, 0.03)
                border.width: 1
                border.color: on ? Qt.rgba(hl.r, hl.g, hl.b, 0.45) : Qt.rgba(fg.r, fg.g, fg.b, 0.10)
                Behavior on color { ColorAnimation { duration: 150 } }

                ColumnLayout {
                    id: chipCol
                    anchors.fill: parent
                    anchors.margins: Kirigami.Units.largeSpacing
                    spacing: Kirigami.Units.smallSpacing
                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: (chip.index + 1) + "."
                            color: chip.fg
                            opacity: 0.45
                            font: Kirigami.Theme.smallFont
                        }
                        Item { Layout.fillWidth: true }
                        QQC2.Switch {
                            checked: chip.on
                            // The last visible item cannot be switched off: the panel must not end up empty
                            enabled: !chip.on || chips.visibleCount > 1
                            onToggled: chips.toggled(chip.modelData, checked)
                        }
                    }
                    // A small sample of the item itself
                    Item {
                        Layout.alignment: Qt.AlignHCenter
                        implicitWidth: Kirigami.Units.iconSizes.medium * 2.2
                        implicitHeight: Kirigami.Units.iconSizes.medium
                        opacity: chip.on ? 1 : 0.35
                        Loader {
                            id: sampleLoader
                            anchors.fill: parent
                            sourceComponent: chips.sample
                        }
                        // The sample's root carries itemId; the loaded item's type is not known here
                        Binding {
                            target: sampleLoader.item
                            property: "itemId"
                            value: chip.modelData
                        }
                    }
                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: chips.names[chip.modelData] || chip.modelData
                        color: chip.fg
                        opacity: chip.on ? 1 : 0.5
                        font: Kirigami.Theme.defaultFont
                    }
                    RowLayout {
                        Layout.alignment: Qt.AlignHCenter
                        QQC2.ToolButton {
                            icon.name: "go-previous"
                            enabled: chip.index > 0
                            onClicked: chips.moved(chip.index, -1)
                            QQC2.ToolTip.text: Tr.i18nc("@info:tooltip", "Move left")
                            QQC2.ToolTip.visible: hovered
                            QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        }
                        QQC2.ToolButton {
                            icon.name: "go-next"
                            enabled: chip.index < chips.order.length - 1
                            onClicked: chips.moved(chip.index, 1)
                            QQC2.ToolTip.text: Tr.i18nc("@info:tooltip", "Move right")
                            QQC2.ToolTip.visible: hovered
                            QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                        }
                    }
                }
            }
        }
    }
}
