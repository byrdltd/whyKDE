import QtQuick
import org.kde.kirigami as Kirigami

// Small flat rounded button (icon or text)
Rectangle {
    id: nb
    property string iconName: ""
    property string label: ""
    signal clicked()

    readonly property color fg: Kirigami.Theme.textColor
    readonly property real s: Kirigami.Units.gridUnit

    implicitHeight: s * 1.5
    implicitWidth: label.length > 0 ? txt.implicitWidth + s * 1.1 : implicitHeight
    radius: height / 2
    color: Qt.rgba(fg.r, fg.g, fg.b, ma.pressed ? 0.16 : (ma.containsMouse ? 0.09 : 0))
    Behavior on color { ColorAnimation { duration: 120 } }

    Kirigami.Icon {
        anchors.centerIn: parent
        visible: nb.iconName.length > 0
        source: nb.iconName
        width: nb.s * 0.9
        height: width
        color: nb.fg
        isMask: true
    }
    Text {
        id: txt
        anchors.centerIn: parent
        visible: nb.label.length > 0
        text: nb.label
        color: Kirigami.Theme.highlightColor
        font.pixelSize: nb.s * 0.72
        font.weight: Font.DemiBold
    }
    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: nb.clicked()
    }
}
