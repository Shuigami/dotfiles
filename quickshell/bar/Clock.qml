import QtQuick
import Quickshell

import "../utils/"

Row {
    anchors.centerIn: parent
    anchors.verticalCenterOffset: 2
    spacing: 10

    scale: hover.hovered ? 1.07 : 1
    Behavior on scale { Bounce {} }

    HoverHandler {
        id: hover
        cursorShape: Qt.PointingHandCursor
    }
    TapHandler { onTapped: Panels.toggle("calendar") }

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
        width: hover.hovered ? 14 : 4
        height: 4
        radius: 2
        Behavior on width { Bounce {} }
        color: ColorLoader.getColor("accent")
    }

    Text {
        text: Qt.formatDateTime(clock.date, "ddd d MMM")
        color: ColorLoader.alpha("fg", hover.hovered ? 1 : 0.7)
        Behavior on color { Fade {} }
        font.pixelSize: 16
        font.family: "Rubik"
    }
}
