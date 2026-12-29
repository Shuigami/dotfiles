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
        { icon: "assets/refresh.png", name: "Restart", offsetX: 0, offsetY: -3, scale: 0.95, confirm: true, command: "systemctl reboot" },
        { icon: "assets/power.png", name: "Turn Off", offsetX: 0, offsetY: -1, scale: 0.95, confirm: true, command: "systemctl poweroff" },
        { icon: "assets/logout.png", name: "Log Out", offsetX: 9, offsetY: 3, scale: 1.0, confirm: true, command: "bspc quit" },
        { icon: "assets/padlock.png", name: "Lock", offsetX: 0, offsetY: -3, scale: 0.9, command: "slock" },
    ]

    function move(delta) {
        if (selectedCell === -1) selectedCell = delta > 0 ? 0 : options.length - 1;
        else selectedCell = (selectedCell + delta + options.length) % options.length;
    }

    // Anything that closes the session needs a second press
    property bool awaitingConfirm: false
    onSelectedCellChanged: awaitingConfirm = false

    Timer {
        interval: 3000
        running: powermenuWindow.awaitingConfirm
        onTriggered: powermenuWindow.awaitingConfirm = false
    }

    function runSelected() {
        if (selectedCell === -1) return;
        if (options[selectedCell].confirm && !awaitingConfirm) {
            awaitingConfirm = true;
            return;
        }
        awaitingConfirm = false;
        powermenuCommandProcess.command = ["bash", "-c", options[selectedCell].command];
        powermenuCommandProcess.running = true;
        Panels.close("powermenu");
    }

    PointerGuard { id: pointer }

    onVisibleChanged: {
        selectedCell = -1;
        pointer.reset();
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
                readonly property bool confirming: isSelected && powermenuWindow.awaitingConfirm
                readonly property color contentColor: isSelected ? ColorLoader.getColor("bg") : ColorLoader.getColor("fg")

                width: 210
                height: 200
                radius: 10
                color: confirming ? ColorLoader.getColor("red") : isSelected ? ColorLoader.getColor("accent") : ColorLoader.getColor("bg")
                border.color: isSelected ? color : ColorLoader.getColor("desactive")
                border.width: 2

                Behavior on color { Fade {} }

                scale: isSelected ? 1.06 : 1
                z: isSelected ? 1 : 0
                Behavior on scale { Bounce {} }

                Item {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 38
                    width: 80
                    height: 80
                    scale: cell.isSelected ? 1.15 : 1
                    Behavior on scale { Bounce {} }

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
                    text: cell.confirming ? "Press again" : cell.modelData.name
                    color: cell.contentColor
                    font.pixelSize: 16
                    font.family: "Rubik"
                    font.weight: Font.Medium
                }

                Text {
                    x: 14
                    y: 10
                    text: cell.index + 1
                    color: cell.contentColor
                    opacity: 0.5
                    font.pixelSize: 13
                    font.family: "Rubik"
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPositionChanged: mouse => { if (pointer.moved(this, mouse)) powermenuWindow.selectedCell = cell.index; }
                    onClicked: {
                        powermenuWindow.selectedCell = cell.index;
                        powermenuWindow.runSelected();
                    }
                }
            }
        }
    }

    Shortcut { sequence: "Escape"; onActivated: Panels.close("powermenu") }
    Instantiator {
        model: powermenuWindow.options.length
        Shortcut {
            required property int index
            sequence: String(index + 1)
            onActivated: {
                powermenuWindow.selectedCell = index;
                powermenuWindow.runSelected();
            }
        }
    }
    Shortcut { sequence: "Left"; onActivated: powermenuWindow.move(-1) }
    Shortcut { sequence: "Right"; onActivated: powermenuWindow.move(1) }
    Shortcut { sequences: ["Return", "Enter"]; onActivated: powermenuWindow.runSelected() }

    Process {
        id: powermenuCommandProcess
    }
}
