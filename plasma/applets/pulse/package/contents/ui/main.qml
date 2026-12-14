pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    id: root

    Data {
        id: store
        cfg: Plasmoid.configuration
    }

    preferredRepresentation: compactRepresentation
    toolTipItem: ToolTipCard { d: store }

    compactRepresentation: CompactView {
        d: store
        expanded: root.expanded
        vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
        onActivated: root.expanded = !root.expanded
    }
    fullRepresentation: FullView {
        d: store
        // The size comes from the content: the popup follows the number of devices
        Layout.minimumWidth: implicitWidth
        Layout.minimumHeight: implicitHeight
        Layout.preferredWidth: implicitWidth
        Layout.preferredHeight: implicitHeight
        Layout.maximumWidth: implicitWidth
        Layout.maximumHeight: implicitHeight
    }
}
