import QtQuick
import "../utils"

Rectangle {
    id: button

    property string icon
    property bool primary: false
    signal clicked()

    width: 34
    height: 34
    radius: width / 2
    scale: mouseArea.containsMouse ? (mouseArea.pressed ? 0.92 : 1.14) : 1
    Behavior on scale { Bounce {} }
    Behavior on color { Fade {} }
    opacity: enabled ? 1 : 0.35
    color: primary ? ColorLoader.getColor("accent") : ColorLoader.alpha("fg", mouseArea.containsMouse ? 0.18 : 0.08)

    Text {
        anchors.centerIn: parent
        text: button.icon
        color: button.primary ? ColorLoader.getColor("bg") : ColorLoader.getColor("fg")
        font.pixelSize: 17
        font.family: "FiraCode Nerd Font"
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: button.clicked()
    }
}
