import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Controls
import "../utils"

FloatingWindow {
    id: dmenuWindow
    implicitWidth: 1000
    implicitHeight: 500
    visible: false
    
    color: "transparent"

    title: "dmenu"

    onVisibleChanged: {
        if (visible) {
            rightPart.resetPointer();
            rightPart.refresh();
            leftPart.focusSearch();
        } else {
            Panels.close("dmenu");
            clearFilterTimer.restart();
        }
    }

    Connections {
        target: Panels
        function onCurrentChanged() { dmenuWindow.visible = Panels.current === "dmenu"; }
    }

    Rectangle {
        anchors.fill: parent
        anchors {
            leftMargin: 8
            topMargin: 8
            rightMargin: 8
            bottomMargin: 8
        }
        radius: 10
        color: ColorLoader.getColor("bg")
        border.color: ColorLoader.getColor("accent")
        border.width: 2

        LeftPart { id: leftPart }
        RightPart {
            id: rightPart
            filterText: leftPart.filterText
            onLaunched: {
                Panels.close("dmenu");
            }
        }

        Timer {
            id: clearFilterTimer
            interval: 500
            repeat: false
            onTriggered: leftPart.filterText = ""
        }

        Shortcut {
            sequence: "Escape"
            onActivated: {
                Panels.close("dmenu");
            }
        }

        Shortcut {
            sequence: "Up"
            context: Qt.ApplicationShortcut
            onActivated: rightPart.moveSelection(-1)
        }
        Shortcut {
            sequence: "Down"
            context: Qt.ApplicationShortcut
            onActivated: rightPart.moveSelection(1)
        }
        Shortcut {
            sequence: "Enter"
            context: Qt.ApplicationShortcut
            onActivated: rightPart.launchCurrent()
        }

        Shortcut {
            sequence: "Return"
            context: Qt.ApplicationShortcut
            onActivated: rightPart.launchCurrent()
        }
    }
}
