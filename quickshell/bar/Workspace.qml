import QtQuick
import Quickshell.Io

import "../utils/"

Item {
    id: workspace

    property string workspaceText: ""
    property bool active: false
    property bool occupied: false
    property bool isMusic: false

    // Hovering grows the pill inside its slot without moving the neighbours
    property real baseWidth: active ? 28 : 8
    Behavior on baseWidth { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

    implicitHeight: parent ? parent.height : 0
    implicitWidth: isMusic ? 30 : baseWidth + 14

    Rectangle {
        id: pill
        visible: !workspace.isMusic
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 2

        width: workspace.active ? (mouseArea.containsMouse ? 34 : 28) : mouseArea.containsMouse ? 14 : 8
        height: mouseArea.containsMouse ? 10 : 8
        radius: height / 2
        color: workspace.active ? ColorLoader.getColor("accent")
             : workspace.occupied ? ColorLoader.alpha("fg", 0.85)
             : ColorLoader.alpha("fg", mouseArea.containsMouse ? 0.6 : 0.22)

        Behavior on width { Bounce {} }
        Behavior on height { Bounce {} }
        Behavior on color { ColorAnimation { duration: 220 } }
    }

    Text {
        visible: workspace.isMusic
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 2
        text: "\uf025"
        color: workspace.active ? ColorLoader.getColor("accent") : ColorLoader.alpha("fg", workspace.occupied ? 0.85 : 0.4)
        font.pixelSize: 14
        scale: mouseArea.containsMouse ? 1.25 : 1
        Behavior on scale { Bounce {} }
        Behavior on color { Fade {} }
    }

    Process {
        id: proc
        command: ["bspc", "desktop", "-f", workspace.workspaceText]
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: proc.running = true
    }
}
