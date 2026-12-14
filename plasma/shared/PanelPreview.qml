pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Live panel preview on the settings page: a dark panel strip, the panel view aligned to its right
// and a panel thickness picker. The view is built from the `view` component; its height is the chosen thickness.
SettingsSection {
    id: preview
    property Component view
    property int previewHeight: 32

    title: Tr.i18nc("@title:group", "Preview")
    subtitle: Tr.i18nc("@label", "Panel thickness")

    Item {
        Layout.fillWidth: true
        implicitHeight: Kirigami.Units.gridUnit * 5.2
        Rectangle {                         // panel strip
            anchors.centerIn: parent
            width: Math.min(parent.width - Kirigami.Units.gridUnit * 2, Kirigami.Units.gridUnit * 26)
            height: preview.previewHeight + 6
            radius: Kirigami.Units.cornerRadius * 2
            color: Qt.darker(Kirigami.Theme.backgroundColor, 1.35)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.06)
            Loader {
                anchors.right: parent.right
                anchors.rightMargin: 4
                anchors.verticalCenter: parent.verticalCenter
                height: preview.previewHeight
                width: implicitWidth            // the loaded view's natural width
                sourceComponent: preview.view
            }
        }
        Row {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.rightMargin: Kirigami.Units.smallSpacing
            spacing: 2
            Repeater {
                model: [28, 32, 40, 48]
                QQC2.ToolButton {
                    id: thickness
                    required property int modelData
                    text: modelData
                    checkable: true
                    checked: preview.previewHeight === thickness.modelData
                    onClicked: preview.previewHeight = thickness.modelData
                    font: Kirigami.Theme.smallFont
                }
            }
        }
    }
}
