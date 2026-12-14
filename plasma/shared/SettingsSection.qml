import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

// Settings page section: a heading with a rounded card below it.
// SettingRows go inside; each SettingRow draws the line above itself.
ColumnLayout {
    id: sec
    property string title: ""
    property string subtitle: ""
    default property alias content: inner.data
    readonly property color fg: Kirigami.Theme.textColor

    Layout.fillWidth: true
    spacing: Kirigami.Units.smallSpacing

    RowLayout {
        Layout.fillWidth: true
        Layout.leftMargin: Kirigami.Units.smallSpacing
        visible: sec.title.length > 0
        Kirigami.Heading {
            level: 5
            text: sec.title
            opacity: 0.85
        }
        Item { Layout.fillWidth: true }
        Kirigami.Heading {
            level: 6
            text: sec.subtitle
            opacity: 0.5
            visible: sec.subtitle.length > 0
        }
    }
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: inner.implicitHeight + Kirigami.Units.smallSpacing * 2
        radius: Kirigami.Units.cornerRadius * 2
        color: Qt.rgba(sec.fg.r, sec.fg.g, sec.fg.b, 0.04)
        border.width: 1
        border.color: Qt.rgba(sec.fg.r, sec.fg.g, sec.fg.b, 0.09)
        ColumnLayout {
            id: inner
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Kirigami.Units.smallSpacing
            spacing: 0
        }
    }
}
