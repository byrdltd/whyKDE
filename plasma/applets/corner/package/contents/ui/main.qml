pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    Data {
        id: store
        cfg: Plasmoid.configuration
        systemAccent: Kirigami.Theme.highlightColor
    }

    preferredRepresentation: compactRepresentation
    // A designed card instead of plain text
    toolTipItem: ToolTipCard { d: store }

    compactRepresentation: CompactView {
        d: store
        expanded: root.expanded
        vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
        onActivated: root.expanded = !root.expanded
    }

    fullRepresentation: PopupView {
        d: store
        Layout.minimumWidth: implicitWidth
        Layout.minimumHeight: implicitHeight
        Layout.preferredWidth: implicitWidth
        Layout.preferredHeight: implicitHeight
        // Maximum = minimum: an old popup size stored by Plasma must not squeeze the content
        Layout.maximumWidth: implicitWidth
        Layout.maximumHeight: implicitHeight
    }
}
