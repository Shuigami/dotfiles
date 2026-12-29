pragma Singleton

import Quickshell

// Which popup panel is open ("dmenu", "theme-switcher", "powermenu" or "").
// Only one can be open at a time.
Singleton {
    property string current: ""

    function toggle(name) {
        current = current === name ? "" : name;
    }

    function close(name) {
        if (current === name) current = "";
    }
}
