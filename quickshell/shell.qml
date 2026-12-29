//@ pragma IconTheme Papirus-Dark

import QtQuick
import Quickshell
import Quickshell.Io

import "bar"
import "dmenu"
import "theme-switcher"
import "powermenu"
import "quick-settings"
import "calendar"
import "utils"

ShellRoot {
    Bar {}
    Dmenu {}
    Powermenu {}
    Switcher {}
    QuickSettings {}
    Calendar {}

    // quickshell ipc call panels toggle dmenu
    IpcHandler {
        target: "panels"

        function toggle(name: string): void {
            Panels.toggle(name);
        }
    }
}
