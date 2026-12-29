import QtQuick
import QtQuick.Layouts

import "../utils"

Rectangle {
    anchors {
        right: parent.right
    }

    implicitHeight: parent.height
    implicitWidth: 800

    color: "transparent"

    anchors.rightMargin: 18

    RowLayout {
        anchors {
            right: parent.right
            top: parent.top
            bottom: parent.bottom
        }

        layoutDirection: Qt.RightToLeft

        spacing: 20

        Battery {}
        Bluetooth {}
        Sound {}
        Light {}
        Wifi {}

        // Reminder that notifications are paused
        Text {
            visible: Dnd.active
            text: "󰂛"
            color: ColorLoader.getColor("accent")
            font.pixelSize: 16
            font.family: "FiraCode Nerd Font"
            Layout.topMargin: 4

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: Dnd.toggle()
            }
        }
    }
}