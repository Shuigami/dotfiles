//@ pragma IconTheme Papirus-Dark

import QtQuick
import Quickshell
import Quickshell.Io

import "bar"
import "dmenu"
import "theme-switcher"
import "powermenu"
import "utils"

ShellRoot {
    Bar {}
    Dmenu {}
    Powermenu {}
    Switcher {}

    // quickshell ipc call panels toggle dmenu
    IpcHandler {
        target: "panels"

        function toggle(name: string): void {
            Panels.toggle(name);
        }
    }
}
