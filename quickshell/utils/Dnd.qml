pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// "Do not disturb": pauses dunst
Singleton {
    id: dnd
    property bool active: false

    function toggle() {
        active = !active;
        Quickshell.execDetached(["dunstctl", "set-paused", active ? "true" : "false"]);
    }

    // It can also be changed from outside
    function refresh() { status.running = true; }

    Process {
        id: status
        command: ["dunstctl", "is-paused"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: dnd.active = this.text.trim() === "true"
        }
    }
}
