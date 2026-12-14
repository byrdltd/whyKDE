import QtQuick

// Calendar page: a colored month band on top, the day below.
// style: 0 dark, 1 light, 2 outline
Item {
    id: b
    property real size: 24
    property string month: ""
    property string day: ""
    property int style: 0
    property color accent: "#4c8bd6"
    property real accentStrength: 0.75
    property color fg: "#eff0f1"
    property real textOpacity: 0.85
    property int weight: Font.Medium

    width: size
    height: size
    readonly property real r: size * 0.22
    // Styles with a fixed background have a fixed digit color; the theme's text color is only used in the outline style (on the panel)
    readonly property color body: style === 1 ? "#ececef" : (style === 0 ? "#2b2e34" : "transparent")
    readonly property color number: style === 1 ? "#1d1d1f" : (style === 0 ? "#fcfcfc" : fg)

    Rectangle {               // soft shadow (none in the outline style)
        visible: b.style !== 2
        anchors.fill: parent
        anchors.topMargin: Math.max(1, b.size * 0.04)
        radius: b.r
        color: Qt.rgba(0, 0, 0, 0.25)
    }
    Rectangle {
        anchors.fill: parent
        radius: b.r
        color: b.body
        border.width: b.style === 2 ? 1 : 0
        border.color: Qt.rgba(b.fg.r, b.fg.g, b.fg.b, 0.35)

        Rectangle {
            id: band
            width: parent.width
            height: Math.round(b.size * 0.34)
            topLeftRadius: b.r
            topRightRadius: b.r
            color: Qt.rgba(b.accent.r, b.accent.g, b.accent.b, b.accentStrength)

            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 0.5
                text: b.month
                color: "#ffffff"
                opacity: 0.95
                font.pixelSize: Math.max(7, b.size * 0.23)
                font.weight: Font.Bold
                font.letterSpacing: b.size * 0.02
            }
        }
        Text {
            anchors.top: band.bottom
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            verticalAlignment: Text.AlignVCenter
            text: b.day
            color: b.number
            opacity: b.style === 1 ? 1 : b.textOpacity
            font.pixelSize: b.size * 0.5
            font.weight: b.weight
            font.features: { "tnum": 1 }
        }
    }
}
