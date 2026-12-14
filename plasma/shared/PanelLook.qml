import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Shared panel look settings: size and text. Every panel widget here uses the same measures
// (Corner and Pulse); the page binds its own cfg_ values to these controls. A preset
// (PresetSection) sets these values through applyPreset; widget-specific extras stay in the page.
SettingsSection {
    id: look
    property alias scaleValue: scaleS.value
    property alias spacingValue: spacingS.value
    property alias textOpacityValue: opacityS.value
    property alias fontWeightIndex: weightC.currentIndex
    property alias separators: sepS.checked
    property alias hoverHighlight: hoverS.checked

    readonly property var presets: ({
        minimal:  { s: 90,  sp: 90,  o: 68,  w: 0, sep: false },
        balanced: { s: 100, sp: 100, o: 82,  w: 1, sep: true },
        bold:     { s: 120, sp: 110, o: 100, w: 2, sep: true }
    })
    function applyPreset(name) {
        var v = presets[name];
        scaleS.value = v.s; spacingS.value = v.sp; opacityS.value = v.o; weightC.currentIndex = v.w; sepS.checked = v.sep;
    }

    title: Tr.i18nc("@title:group", "Size and text")
    SettingRow {
        first: true
        title: Tr.i18nc("@label", "Size")
        description: Tr.i18nc("@info", "Relative to the panel thickness; never overflows the panel.")
        ConfigSlider { id: scaleS; from: 70; to: 150 }
    }
    SettingRow {
        title: Tr.i18nc("@label", "Item spacing")
        ConfigSlider { id: spacingS; from: 40; to: 220; step: 10 }
    }
    SettingRow {
        title: Tr.i18nc("@label", "Text brightness")
        description: Tr.i18nc("@info", "Lower values look calmer on the panel.")
        ConfigSlider { id: opacityS; from: 40; to: 100 }
    }
    SettingRow {
        title: Tr.i18nc("@label", "Font weight")
        QQC2.ComboBox {
            id: weightC
            model: [Tr.i18nc("@item:inlistbox font weight", "Normal"), Tr.i18nc("@item:inlistbox font weight", "Medium"), Tr.i18nc("@item:inlistbox font weight", "Semibold"), Tr.i18nc("@item:inlistbox font weight", "Bold")]
            Layout.preferredWidth: Kirigami.Units.gridUnit * 8
        }
    }
    SettingRow {
        title: Tr.i18nc("@label", "Separators")
        description: Tr.i18nc("@info", "A thin vertical line between items.")
        QQC2.Switch { id: sepS }
    }
    SettingRow {
        title: Tr.i18nc("@label", "Highlight on hover")
        QQC2.Switch { id: hoverS }
    }
}
