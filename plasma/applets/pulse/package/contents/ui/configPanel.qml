pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page

    // ---- Saved settings ----
    property string cfg_itemOrder
    property bool cfg_showCpu
    property bool cfg_showGpu
    property bool cfg_showRam
    property bool cfg_showNet
    property alias cfg_scale: look.scaleValue
    property alias cfg_spacing: look.spacingValue
    property alias cfg_textOpacity: look.textOpacityValue
    property alias cfg_fontWeight: look.fontWeightIndex
    property alias cfg_showSeparators: look.separators
    property alias cfg_hoverHighlight: look.hoverHighlight
    property alias cfg_netShowUpload: uploadS.checked
    property alias cfg_netUnit: unitC.currentIndex
    // For the preview's readings and colors (read only here, edited elsewhere)
    property string cfg_gpuSensor
    property int cfg_updateMs
    property string cfg_netInterface
    property int cfg_cpuCool
    property int cfg_cpuHot
    property int cfg_gpuCool
    property int cfg_gpuHot
    property int cfg_ramCool
    property int cfg_ramHot

    readonly property var names: ({ cpu: Tr.i18nc("@label device", "CPU"), gpu: Tr.i18nc("@label device", "GPU"), ram: Tr.i18nc("@label device", "Memory"), net: Tr.i18nc("@label device", "Network") })
    readonly property var shown: ({ cpu: cfg_showCpu, gpu: cfg_showGpu, ram: cfg_showRam, net: cfg_showNet })
    function setShown(n, v) {
        if (n === "cpu") cfg_showCpu = v;
        else if (n === "gpu") cfg_showGpu = v;
        else if (n === "ram") cfg_showRam = v;
        else cfg_showNet = v;
    }
    function move(i, dir) {
        var o = previewData.order.slice(), j = i + dir;
        if (j < 0 || j >= o.length) return;
        var t = o[i]; o[i] = o[j]; o[j] = t;
        cfg_itemOrder = o.join(",");
    }

    // ---- Live preview: real readings with the settings on the page ----
    QtObject {
        id: live
        property string itemOrder: page.cfg_itemOrder
        property bool showCpu: page.cfg_showCpu
        property bool showGpu: page.cfg_showGpu
        property bool showRam: page.cfg_showRam
        property bool showNet: page.cfg_showNet
        property int scale: page.cfg_scale
        property int spacing: page.cfg_spacing
        property int textOpacity: page.cfg_textOpacity
        property int fontWeight: page.cfg_fontWeight
        property bool showSeparators: page.cfg_showSeparators
        property bool hoverHighlight: page.cfg_hoverHighlight
        property bool netShowUpload: page.cfg_netShowUpload
        property int netUnit: page.cfg_netUnit
        property string gpuSensor: page.cfg_gpuSensor
        property int updateMs: page.cfg_updateMs
        property string netInterface: page.cfg_netInterface
        property int cpuCool: page.cfg_cpuCool
        property int cpuHot: page.cfg_cpuHot
        property int gpuCool: page.cfg_gpuCool
        property int gpuHot: page.cfg_gpuHot
        property int ramCool: page.cfg_ramCool
        property int ramHot: page.cfg_ramHot
    }
    Data {
        id: previewData
        objectName: "previewData"             // found by tests/tst_config.qml and the preview
        cfg: live
    }

    ColumnLayout {
        width: parent.width
        spacing: Kirigami.Units.largeSpacing * 1.5

        // ---- Preview ----
        PanelPreview {
            view: Component { CompactView { d: previewData } }
        }

        // ---- Presets ----
        PresetSection {
            objectName: "presets"
            onChosen: name => look.applyPreset(name)
        }

        // ---- Items ----
        OrderChips {
            objectName: "items"
            order: previewData.order
            names: page.names
            shown: page.shown
            onToggled: (itemId, on) => page.setShown(itemId, on)
            onMoved: (index, dir) => page.move(index, dir)
            // The item's icon and current value
            sample: Component {
                Item {
                    id: sample
                    property string itemId
                    readonly property bool isNet: itemId === "net"
                    readonly property var dev: {
                        var all = previewData.devices;
                        for (let i = 0; i < all.length; i++) if (all[i].id === sample.itemId) return all[i];
                        return null;
                    }
                    Row {
                        anchors.centerIn: parent
                        spacing: Kirigami.Units.smallSpacing
                        Kirigami.Icon {
                            anchors.verticalCenter: parent.verticalCenter
                            width: Kirigami.Units.iconSizes.smallMedium
                            height: width
                            source: Qt.resolvedUrl("../icons/" + sample.itemId + ".svg")
                            isMask: true
                            color: Kirigami.Theme.textColor
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: !sample.dev ? "–" : (sample.isNet ? previewData.speed(sample.dev.down)
                                                                   : previewData.percent(sample.dev.usage))
                            color: Kirigami.Theme.textColor
                            font.weight: Font.Medium
                            font.features: { "tnum": 1 }
                        }
                    }
                }
            }
        }

        // ---- Size and text ----
        PanelLook { id: look }

        // ---- Network ----
        SettingsSection {
            title: Tr.i18nc("@title:group", "Network")
            SettingRow {
                first: true
                title: Tr.i18nc("@label", "Upload speed")
                description: Tr.i18nc("@info", "Shows the upload next to the download on the panel; both are always in the tooltip and the popup.")
                enabled: page.cfg_showNet
                QQC2.Switch { id: uploadS }
            }
            SettingRow {
                title: Tr.i18nc("@label", "Unit")
                description: Tr.i18nc("@info", "Bytes: the unit of browsers and download managers. Bits: the unit of internet plans.")
                enabled: page.cfg_showNet
                QQC2.ComboBox {
                    id: unitC
                    model: [Tr.i18nc("@item:inlistbox", "Bytes (MB/s)"), Tr.i18nc("@item:inlistbox", "Bits (Mbit/s)")]
                    Layout.preferredWidth: Kirigami.Units.gridUnit * 8
                }
            }
        }

        Item { implicitHeight: Kirigami.Units.largeSpacing }
    }
}
