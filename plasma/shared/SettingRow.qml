import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// One settings row: title and description on the left, the control on the right.
Item {
    id: row
    property string title: ""
    property string description: ""
    property bool first: false
    default property alias control: holder.data
    readonly property color fg: Kirigami.Theme.textColor

    Layout.fillWidth: true
    implicitHeight: Math.max(Kirigami.Units.gridUnit * 2.6, lay.implicitHeight + Kirigami.Units.largeSpacing)
    opacity: enabled ? 1 : 0.45

    Rectangle {                         // thin line between rows
        visible: !row.first
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: Kirigami.Units.largeSpacing
        anchors.rightMargin: Kirigami.Units.largeSpacing
        height: 1
        color: Qt.rgba(row.fg.r, row.fg.g, row.fg.b, 0.08)
    }

    RowLayout {
        id: lay
        anchors.fill: parent
        anchors.leftMargin: Kirigami.Units.largeSpacing
        anchors.rightMargin: Kirigami.Units.largeSpacing
        spacing: Kirigami.Units.largeSpacing

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            Text {
                Layout.fillWidth: true
                text: row.title
                color: row.fg
                font: Kirigami.Theme.defaultFont
                elide: Text.ElideRight
            }
            Text {
                Layout.fillWidth: true
                visible: row.description.length > 0
                text: row.description
                color: row.fg
                opacity: 0.55
                font: Kirigami.Theme.smallFont
                wrapMode: Text.WordWrap
            }
        }
        RowLayout {
            id: holder
            Layout.alignment: Qt.AlignVCenter | Qt.AlignRight
            spacing: Kirigami.Units.smallSpacing
        }
    }
}
