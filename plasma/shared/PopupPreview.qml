import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Popup preview on the settings page: the real view inside a frame, scaled down to fit the page width
// (and, when given, at most maxPreviewHeight). The view is built from the `view` component; its real
// size is shown next to the title.
SettingsSection {
    id: preview
    property Component view
    property real maxPreviewHeight: Infinity

    title: Tr.i18nc("@title:group", "Preview")
    subtitle: loader.item ? Tr.i18nc("@label %1 width, %2 height in pixels", "Actual size %1 × %2 px", Math.round(box.w), Math.round(box.h)) : ""

    Item {
        id: box
        Layout.fillWidth: true
        // The Loader's natural size is that of the loaded view
        readonly property real w: Math.max(1, loader.implicitWidth)
        readonly property real h: loader.implicitHeight
        readonly property real k: Math.min(1, (width - Kirigami.Units.gridUnit * 2) / w, preview.maxPreviewHeight / h) * 0.92
        implicitHeight: h * k + Kirigami.Units.gridUnit * 1.2
        Rectangle {
            anchors.centerIn: parent
            width: box.w * box.k + 12
            height: box.h * box.k + 12
            radius: Kirigami.Units.cornerRadius * 3
            color: Kirigami.Theme.backgroundColor
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.07)
            Loader {
                id: loader
                x: 6; y: 6
                width: box.w
                height: box.h
                transformOrigin: Item.TopLeft
                scale: box.k
                sourceComponent: preview.view
            }
        }
    }
}
