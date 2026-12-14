import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

// Presets: Minimal, Balanced, Bold. The choice is reported to the page; the page sets the shared values
// through PanelLook.applyPreset and the widget-specific ones itself.
SettingsSection {
    id: presets
    property string description: Tr.i18nc("@info", "Changes the size and text settings together; you can fine-tune each one afterwards.")
    signal chosen(string name)

    title: Tr.i18nc("@title:group", "Presets")
    SettingRow {
        first: true
        title: Tr.i18nc("@label", "One-click look")
        description: presets.description
        QQC2.Button { text: Tr.i18nc("@action:button preset", "Minimal"); onClicked: presets.chosen("minimal") }
        QQC2.Button { text: Tr.i18nc("@action:button preset", "Balanced"); onClicked: presets.chosen("balanced") }
        QQC2.Button { text: Tr.i18nc("@action:button preset", "Bold"); onClicked: presets.chosen("bold") }
    }
}
