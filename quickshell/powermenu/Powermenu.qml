import Quickshell
import Quickshell.Io
import QtQuick
import Qt5Compat.GraphicalEffects
import "../utils"

FloatingWindow {
    id: powermenuWindow
    implicitWidth: 1250
    implicitHeight: 300
    visible: false

    color: "transparent"
    title: "powermenu"

    property int selectedCell: -1
    property var options: [
        { icon: "assets/sleep.png", name: "Sleep", offsetX: 2, offsetY: 0, scale: 0.84, command: "amixer set Master mute && systemctl suspend && slock" },
        { icon: "assets/refresh.png", name: "Restart", offsetX: 0, offsetY: -3, scale: 0.95, command: "systemctl reboot" },
        { icon: "assets/power.png", name: "Turn Off", offsetX: 0, offsetY: -1, scale: 0.95, command: "systemctl poweroff" },
        { icon: "assets/logout.png", name: "Log Out", offsetX: 9, offsetY: 3, scale: 1.0, command: "bspc quit" },
        { icon: "assets/padlock.png", name: "Lock", offsetX: 0, offsetY: -3, scale: 0.9, command: "slock" },
    ]

    function move(delta) {
        if (selectedCell === -1) selectedCell = delta > 0 ? 0 : options.length - 1;
        else selectedCell = (selectedCell + delta + options.length) % options.length;
    }

    function runSelected() {
        if (selectedCell === -1) return;
        powermenuCommandProcess.command = ["bash", "-c", options[selectedCell].command];
        powermenuCommandProcess.running = true;
        Panels.close("powermenu");
    }

    onVisibleChanged: {
        selectedCell = -1;
        if (!visible) Panels.close("powermenu");
    }

    Connections {
        target: Panels
        function onCurrentChanged() { powermenuWindow.visible = Panels.current === "powermenu"; }
    }

    Row {
        anchors.centerIn: parent
        spacing: 16

        Repeater {
            model: powermenuWindow.options

            delegate: Rectangle {
                id: cell

                required property var modelData
                required property int index
                readonly property bool isSelected: powermenuWindow.selectedCell === index
                readonly property color contentColor: isSelected ? ColorLoader.getColor("bg") : ColorLoader.getColor("fg")

                width: 210
                height: 200
                radius: 10
                color: isSelected ? ColorLoader.getColor("accent") : ColorLoader.getColor("bg")
                border.color: isSelected ? ColorLoader.getColor("accent") : ColorLoader.getColor("desactive")
                border.width: 2

                Behavior on color { ColorAnimation { duration: 140 } }

                Item {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 38
                    width: 80
                    height: 80

                    Image {
                        id: iconImage
                        anchors.centerIn: parent
                        anchors.horizontalCenterOffset: cell.modelData.offsetX
                        anchors.verticalCenterOffset: cell.modelData.offsetY
                        source: cell.modelData.icon
                        width: 80 * cell.modelData.scale
                        height: 80 * cell.modelData.scale
                        fillMode: Image.PreserveAspectFit
                        visible: false
                    }

                    ColorOverlay {
                        anchors.fill: iconImage
                        source: iconImage
                        color: cell.contentColor
                    }
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 26
                    text: cell.modelData.name
                    color: cell.contentColor
                    font.pixelSize: 16
                    font.family: "Rubik"
                    font.weight: Font.Medium
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    // Movement, not entry: opening the menu under the pointer selects nothing
                    onPositionChanged: powermenuWindow.selectedCell = cell.index
                    onClicked: {
                        powermenuWindow.selectedCell = cell.index;
                        powermenuWindow.runSelected();
                    }
                }
            }
        }
    }

    Shortcut { sequence: "Escape"; onActivated: Panels.close("powermenu") }
    Shortcut { sequence: "Left"; onActivated: powermenuWindow.move(-1) }
    Shortcut { sequence: "Right"; onActivated: powermenuWindow.move(1) }
    Shortcut { sequences: ["Return", "Enter"]; onActivated: powermenuWindow.runSelected() }

    Process {
        id: powermenuCommandProcess
    }
}
