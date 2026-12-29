import QtQuick
import Quickshell

import "../utils/"

Row {
    anchors.centerIn: parent
    anchors.verticalCenterOffset: 2
    spacing: 10

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Text {
        text: Qt.formatDateTime(clock.date, "HH:mm")
        color: ColorLoader.getColor("fg")
        font.pixelSize: 16
        font.family: "Rubik"
        font.weight: Font.Medium
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 4
        height: 4
        radius: 2
        color: ColorLoader.getColor("accent")
    }

    Text {
        text: Qt.formatDateTime(clock.date, "ddd d MMM")
        color: ColorLoader.alpha("fg", 0.7)
        font.pixelSize: 16
        font.family: "Rubik"
    }
}
