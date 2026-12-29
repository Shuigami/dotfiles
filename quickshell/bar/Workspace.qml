import QtQuick
import Quickshell.Io

import "../utils/"

Item {
    id: workspace

    property string workspaceText: ""
    property bool active: false
    property bool occupied: false
    property bool isMusic: false

    implicitHeight: parent ? parent.height : 0
    implicitWidth: isMusic ? 30 : pill.width + 14

    Rectangle {
        id: pill
        visible: !workspace.isMusic
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 2

        width: workspace.active ? 28 : 8
        height: 8
        radius: 4
        color: workspace.active ? ColorLoader.getColor("accent")
             : workspace.occupied ? ColorLoader.alpha("fg", 0.85)
             : ColorLoader.alpha("fg", mouseArea.containsMouse ? 0.5 : 0.22)

        Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        Behavior on color { ColorAnimation { duration: 220 } }
    }

    Text {
        visible: workspace.isMusic
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 2
        text: "\uf025"
        color: workspace.active ? ColorLoader.getColor("accent") : ColorLoader.alpha("fg", workspace.occupied ? 0.85 : 0.4)
        font.pixelSize: 14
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
