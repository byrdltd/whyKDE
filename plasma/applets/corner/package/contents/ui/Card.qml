import QtQuick
import org.kde.kirigami as Kirigami
import "Surface.js" as Surface

Rectangle {
    readonly property color fg: Kirigami.Theme.textColor
    radius: Kirigami.Units.gridUnit * 0.7
    color: Qt.rgba(fg.r, fg.g, fg.b, Surface.cardTint)
    border.width: 1
    border.color: Qt.rgba(fg.r, fg.g, fg.b, 0.07)
}
