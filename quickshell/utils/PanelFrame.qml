import QtQuick
import Quickshell

// A popup window opened by name through Panels; Escape closes it
FloatingWindow {
    id: frame

    required property string name

    title: name
    color: "transparent"
    visible: false

    onVisibleChanged: if (!visible) Panels.close(name)

    Connections {
        target: Panels
        function onCurrentChanged() { frame.visible = Panels.current === frame.name; }
    }

    Shortcut {
        sequence: "Escape"
        onActivated: Panels.close(frame.name)
    }
}
