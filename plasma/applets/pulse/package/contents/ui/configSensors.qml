pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import "TempPalette.js" as TempPalette

KCM.SimpleKCM {
    id: page
    property string cfg_gpuSensor
    property string cfg_netInterface
    property alias cfg_updateMs: rateS.value
    property alias cfg_cpuCool: cpuCoolS.value
    property alias cfg_cpuHot: cpuHotS.value
    property alias cfg_gpuCool: gpuCoolS.value
    property alias cfg_gpuHot: gpuHotS.value
    property alias cfg_ramCool: ramCoolS.value
    property alias cfg_ramHot: ramHotS.value

    // The options are what the sensor service offers; a saved value that is not in the list still shows (the card may have been removed)
    QtObject { id: live; property string gpuSensor: ""; property string netInterface: ""; property int updateMs: 2000 }
    Data { id: found; objectName: "sensorData"; cfg: live }
    function withSaved(list, saved) {
        return saved && list.every(function (x) { return x.id !== saved }) ? list.concat([{ id: saved, name: saved }]) : list;
    }
    readonly property var gpuOptions: [{ id: "", name: Tr.i18nc("@item:inlistbox", "Automatic (the card with the most memory)") }]
        .concat(withSaved(found.gpuChoices, cfg_gpuSensor))
    readonly property var netOptions: [{ id: "", name: Tr.i18nc("@item:inlistbox", "All (the sum of all interfaces)") }]
        .concat(withSaved(found.netChoices.map(function (n) { return { id: n, name: n } }), cfg_netInterface))
    function indexOf(options, id) {
        for (let i = 0; i < options.length; i++) if (options[i].id === id) return i;
        return 0;
    }

    ColumnLayout {
        width: parent.width
        spacing: Kirigami.Units.largeSpacing * 1.5

        SettingsSection {
            title: Tr.i18nc("@title:group", "Readings")
            subtitle: Tr.i18nc("@label", "KDE sensor service")
            SettingRow {
                first: true
                title: Tr.i18nc("@label", "Refresh")
                description: Tr.i18nc("@info", "How often the numbers on the panel update. The curve always samples every 2 seconds.")
                ConfigSlider { id: rateS; from: 250; to: 5000; step: 250; label: function (v) { return Tr.i18nc("@label milliseconds", "%1 ms", v) } }
            }
            SettingRow {
                title: Tr.i18nc("@label", "GPU")
                description: Tr.i18nc("@info", "With an integrated GPU too, automatic picks the one with more memory.")
                QQC2.ComboBox {
                    objectName: "gpuChoice"
                    Layout.preferredWidth: Kirigami.Units.gridUnit * 14
                    model: page.gpuOptions
                    textRole: "name"
                    currentIndex: page.indexOf(page.gpuOptions, page.cfg_gpuSensor)
                    onActivated: index => page.cfg_gpuSensor = page.gpuOptions[index].id
                }
            }
            SettingRow {
                title: Tr.i18nc("@label", "Network interface")
                description: Tr.i18nc("@info", "The network speed is read from this interface.")
                QQC2.ComboBox {
                    objectName: "netChoice"
                    Layout.preferredWidth: Kirigami.Units.gridUnit * 14
                    model: page.netOptions
                    textRole: "name"
                    currentIndex: page.indexOf(page.netOptions, page.cfg_netInterface)
                    onActivated: index => page.cfg_netInterface = page.netOptions[index].id
                }
            }
        }

        SettingsSection {
            title: Tr.i18nc("@title:group", "Color thresholds")
            subtitle: "°C"
            SettingRow {
                first: true
                title: Tr.i18nc("@label", "Color scale")
                description: Tr.i18nc("@info", "The icon is blue at the cool end and red at the hot end. The hot end should be the part's maximum temperature from its maker.")
                // One gradient between each pair of palette stops; widths follow the degree ranges
                Row {
                    id: bar
                    readonly property var stops: TempPalette.stops
                    readonly property real span: stops[stops.length - 1][0] - stops[0][0]
                    Repeater {
                        model: bar.stops.length - 1
                        Rectangle {
                            id: piece
                            required property int index
                            readonly property var from: bar.stops[index]
                            readonly property var to: bar.stops[index + 1]
                            width: Kirigami.Units.gridUnit * 9 * (to[0] - from[0]) / bar.span
                            height: Kirigami.Units.smallSpacing * 2
                            gradient: Gradient {
                                orientation: Gradient.Horizontal
                                GradientStop { position: 0; color: page.rgb(piece.from[1]) }
                                GradientStop { position: 1; color: page.rgb(piece.to[1]) }
                            }
                        }
                    }
                }
            }
            SettingRow {
                title: Tr.i18nc("@label device", "CPU")
                QQC2.SpinBox { id: cpuCoolS; from: 0; to: 120 }
                QQC2.Label { text: "–" }
                QQC2.SpinBox { id: cpuHotS; from: 0; to: 120 }
            }
            SettingRow {
                title: Tr.i18nc("@label device", "GPU")
                QQC2.SpinBox { id: gpuCoolS; from: 0; to: 120 }
                QQC2.Label { text: "–" }
                QQC2.SpinBox { id: gpuHotS; from: 0; to: 120 }
            }
            SettingRow {
                title: Tr.i18nc("@label device", "Memory")
                QQC2.SpinBox { id: ramCoolS; from: 0; to: 120 }
                QQC2.Label { text: "–" }
                QQC2.SpinBox { id: ramHotS; from: 0; to: 120 }
            }
        }

        Item { implicitHeight: Kirigami.Units.largeSpacing }
    }

    function rgb(c) { return Qt.rgba(c[0], c[1], c[2], 1) }
}
