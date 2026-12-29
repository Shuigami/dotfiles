import QtQuick
import "../utils"

// On/off tile. Without `clickable` it only shows a state.
Rectangle {
    id: tile

    property string icon
    property string label
    property string status
    property bool active: false
    property bool clickable: true
    signal clicked()

    readonly property color contentColor: active ? ColorLoader.getColor("bg") : ColorLoader.getColor("fg")

    readonly property bool hovered: clickable && mouseArea.containsMouse

    height: 60
    scale: hovered ? (mouseArea.pressed ? 0.97 : 1.03) : 1
    Behavior on scale { Bounce {} }
    radius: 10
    color: active ? ColorLoader.getColor("accent") : ColorLoader.alpha("fg", hovered ? 0.16 : 0.08)

    Behavior on color { Fade {} }

    Text {
        id: glyph
        anchors.verticalCenter: parent.verticalCenter
        x: 14
        width: 22
        horizontalAlignment: Text.AlignHCenter
        text: tile.icon
        color: tile.contentColor
        font.pixelSize: 20
        scale: tile.hovered ? 1.2 : 1
        Behavior on scale { Bounce {} }
        font.family: "FiraCode Nerd Font"
    }

    Column {
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: glyph.right
        anchors.right: parent.right
        anchors.leftMargin: 12
        anchors.rightMargin: 10
        spacing: 2

        Text {
            width: parent.width
            text: tile.label
            color: tile.contentColor
            font.pixelSize: 13
            font.family: "Rubik"
            font.weight: Font.Medium
            elide: Text.ElideRight
        }
        Text {
            width: parent.width
            text: tile.status
            textFormat: Text.PlainText
            color: tile.contentColor
            opacity: 0.7
            font.pixelSize: 11
            font.family: "Rubik"
            elide: Text.ElideRight
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        enabled: tile.clickable
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: tile.clicked()
    }
}
