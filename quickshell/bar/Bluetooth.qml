import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth
import QtQuick.Controls

import "../utils/"

Rectangle {
    implicitHeight: parent.height
    implicitWidth: bluetoothLayout.implicitWidth

    // Follows BlueZ live over D-Bus
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var connectedDevices: adapter ? adapter.devices.values.filter(d => d.connected) : []
    readonly property bool off: !(adapter?.enabled ?? false)
    readonly property bool connected: !off && connectedDevices.length > 0
    readonly property string bluetoothName: connectedDevices.map(d => d.name).join(", ")

    color: "transparent"

    RowLayout {
        id: bluetoothLayout
        anchors.verticalCenter: parent.verticalCenter
        spacing: 5

        Text {
            id: icon
            text: off ? "󰂲" : connected ? "󰂱" : "󰂯"
            font.pixelSize: 16
            font.family: "Rubik"
            font.weight: Font.Medium
            color: mouseArea.containsMouse ? ColorLoader.getColor("accent") : connected ? ColorLoader.getColor("accent") : ColorLoader.alpha("fg", off ? 0.4 : 1)
            scale: mouseArea.containsMouse ? 1.25 : 1
            Behavior on scale { Bounce {} }
            Behavior on color { Fade {} }
            Layout.alignment: Qt.AlignVCenter
            Layout.topMargin: 4
        }

    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.AllButtons;

        onEntered: if (connected && !bluetoothWidget.visible) bluetoothWindow.visible = true
        onExited: bluetoothWindow.visible = false
        onClicked: (mouse) => {
            if (mouse.button === Qt.LeftButton) {
                bluetoothWidget.visible = !bluetoothWidget.visible
            }
        }
    }

    Window {
        id: bluetoothWindow
        visible: false
        flags: Qt.ToolTip | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint
        color: "transparent"

        x: icon.mapToGlobal(0, 0).x + (icon.width - tooltip.width) / 2
        y: parent.mapToGlobal(0, 0).y + parent.height + 5

        width: popupText.implicitWidth + 20
        height: popupText.implicitHeight + 16

        Rectangle {
            id: tooltip
            anchors.fill: parent
            color: ColorLoader.getColor("bg")
            border.color: ColorLoader.getColor("accent")
            border.width: 1
            radius: 6
        }

        Text {
            id: popupText
            anchors.centerIn: parent
            text: bluetoothName
            color: ColorLoader.getColor("fg")
            font.family: "Rubik"
            font.pixelSize: 12
            font.weight: Font.Medium
        }
    }

    BluetoothWidget {
        id: bluetoothWidget
    }
}
