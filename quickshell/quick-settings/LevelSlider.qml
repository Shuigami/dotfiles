import QtQuick
import "../utils"

// Filled bar from 0 to 1; click, drag or scroll it, click the icon for iconClicked
Item {
    id: slider

    property string icon
    property real value: 0
    property real minimum: 0
    property bool dimmed: false
    signal moved(real value)
    signal iconClicked()

    height: 36

    function request(v) { moved(Math.max(minimum, Math.min(1, v))); }

    Text {
        id: glyph
        anchors.verticalCenter: parent.verticalCenter
        width: 30
        horizontalAlignment: Text.AlignHCenter
        text: slider.icon
        color: ColorLoader.alpha("fg", slider.dimmed ? 0.45 : 1)
        font.pixelSize: 20
        scale: iconArea.containsMouse ? 1.2 : 1
        Behavior on scale { Bounce {} }
        font.family: "FiraCode Nerd Font"

        MouseArea {
            anchors.fill: parent
            id: iconArea
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: slider.iconClicked()
        }
    }

    Rectangle {
        id: track
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: glyph.right
        anchors.right: percent.left
        anchors.leftMargin: 10
        anchors.rightMargin: 8
        height: hovered ? 18 : 14
        radius: height / 2
        Behavior on height { Bounce {} }

        readonly property bool hovered: trackArea.containsMouse || trackArea.pressed

        color: ColorLoader.alpha("fg", 0.14)

        Rectangle {
            height: parent.height
            id: fill
            radius: height / 2
            width: Math.max(height, parent.width * Math.min(1, slider.value))
            color: slider.dimmed ? ColorLoader.alpha("fg", 0.35) : ColorLoader.getColor("accent")
        }

        // Handle, only while the pointer is there
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            x: fill.width - width / 2 - parent.height / 2
            width: 24
            height: 24
            radius: 12
            color: ColorLoader.getColor("fg")
            scale: track.hovered ? 1 : 0
            Behavior on scale { Bounce {} }
        }

        MouseArea {
            id: trackArea
            anchors.fill: parent
            anchors.margins: -10
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            function at(x) { slider.request((x - 10) / track.width); }
            onPressed: mouse => at(mouse.x)
            onPositionChanged: mouse => { if (pressed) at(mouse.x); }
            onWheel: wheel => slider.request(slider.value + (wheel.angleDelta.y > 0 ? 0.05 : -0.05))
        }
    }

    Text {
        id: percent
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        width: 38
        horizontalAlignment: Text.AlignRight
        text: Math.round(slider.value * 100) + "%"
        color: ColorLoader.alpha("fg", 0.8)
        font.pixelSize: 12
        font.family: "Rubik"
    }
}
