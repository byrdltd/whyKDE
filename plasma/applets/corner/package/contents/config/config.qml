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
        icon: "office-calendar"
        source: "configPopup.qml"
    }
    ConfigCategory {
        name: Tr.i18nc("@title settings page", "Location")
        icon: "mark-location"
        source: "configGeneral.qml"
    }
}
