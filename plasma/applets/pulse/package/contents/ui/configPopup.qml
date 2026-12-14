pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page
    property alias cfg_popupScale: scaleS.value
    property alias cfg_showCurves: curvesS.checked
    property alias cfg_showDetails: detailsS.checked
    // For the preview's content (read only here, edited elsewhere)
    property string cfg_itemOrder
    property bool cfg_showCpu
    property bool cfg_showGpu
    property bool cfg_showRam
    property bool cfg_showNet
    property int cfg_netUnit
    property string cfg_gpuSensor
    property int cfg_updateMs
    property string cfg_netInterface
    property int cfg_cpuCool
    property int cfg_cpuHot
    property int cfg_gpuCool
    property int cfg_gpuHot
    property int cfg_ramCool
    property int cfg_ramHot

    QtObject {
        id: live
        property int popupScale: page.cfg_popupScale
        property bool showCurves: page.cfg_showCurves
        property bool showDetails: page.cfg_showDetails
        property string itemOrder: page.cfg_itemOrder
        property bool showCpu: page.cfg_showCpu
        property bool showGpu: page.cfg_showGpu
        property bool showRam: page.cfg_showRam
        property bool showNet: page.cfg_showNet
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
    Data { id: previewData; objectName: "previewData"; cfg: live }

    ColumnLayout {
        width: parent.width
        spacing: Kirigami.Units.largeSpacing * 1.5

        PopupPreview {
            // A tall popup must not cover the page: at most 28 rows high
            maxPreviewHeight: Kirigami.Units.gridUnit * 28
            view: Component { FullView { d: previewData } }
        }

        SettingsSection {
            title: Tr.i18nc("@title:group", "Cards")
            SettingRow {
                first: true
                title: Tr.i18nc("@label", "Popup size")
                description: Tr.i18nc("@info", "The size of the window that opens on click.")
                ConfigSlider { id: scaleS; from: 80; to: 140 }
            }
            SettingRow {
                title: Tr.i18nc("@label", "Curve of the last 2 minutes")
                description: Tr.i18nc("@info", "Usage for devices (colored by temperature), download speed for the network.")
                QQC2.Switch { id: curvesS }
            }
            SettingRow {
                title: Tr.i18nc("@label", "Detail rows")
                description: Tr.i18nc("@info", "Frequency, power, memory; for the network the peak speed and the totals downloaded and uploaded.")
                QQC2.Switch { id: detailsS }
            }
        }

        Item { implicitHeight: Kirigami.Units.largeSpacing }
    }
}
