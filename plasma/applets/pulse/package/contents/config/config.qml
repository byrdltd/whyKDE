import QtQuick
import org.kde.plasma.configuration
import "../ui"

ConfigModel {
    ConfigCategory {
        name: Tr.i18nc("@title settings page", "Panel")
        icon: "preferences-desktop-theme-global"
        source: "configPanel.qml"
    }
    ConfigCategory {
        name: Tr.i18nc("@title settings page", "Details")
        icon: "view-list-details"
        source: "configPopup.qml"
    }
    ConfigCategory {
        name: Tr.i18nc("@title settings page", "Sensors")
        icon: "utilities-system-monitor"
        source: "configSensors.qml"
    }
}
