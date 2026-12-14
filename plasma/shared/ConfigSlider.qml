import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Settings page slider with its value next to it (e.g. "110%")
RowLayout {
    id: root
    property alias value: slider.value
    property alias from: slider.from
    property alias to: slider.to
    property real step: 5
    // Writes the value with its unit; the translation decides where the unit goes ("110%" / "%110")
    property var label: function (v) { return Tr.i18nc("@label percent value", "%1%", v) }

    spacing: Kirigami.Units.smallSpacing
    QQC2.Slider {
        id: slider
        Layout.preferredWidth: Kirigami.Units.gridUnit * 9
        stepSize: root.step
        snapMode: QQC2.Slider.SnapAlways
    }
    QQC2.Label {
        Layout.minimumWidth: Kirigami.Units.gridUnit * 3
        text: root.label(Math.round(slider.value))
        font.features: { "tnum": 1 }
    }
}
