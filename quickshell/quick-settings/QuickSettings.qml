import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import Quickshell.Bluetooth
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire

import "../utils"

PanelFrame {
    id: panel
    name: "quick-settings"
    implicitWidth: 380
    implicitHeight: 412

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var mic: Pipewire.defaultAudioSource
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var player: {
        var players = Mpris.players.values;
        return players.find(p => p.isPlaying) ?? players.find(p => p.trackTitle) ?? null;
    }

    property string wifiName: ""
    property string uptime: ""
    property real brightness: 0

    onVisibleChanged: {
        if (!visible) return;
        Dnd.refresh();
        wifiProcess.running = true;
        uptimeProcess.running = true;
        brightnessProcess.running = true;
    }

    // Volumes are only readable on tracked nodes
    PwObjectTracker { objects: [panel.sink, panel.mic] }

    Process {
        id: wifiProcess
        command: ["iwgetid", "-r"]
        stdout: StdioCollector { onStreamFinished: panel.wifiName = this.text.trim() }
    }
    Process {
        id: uptimeProcess
        command: ["uptime", "-p"]
        stdout: StdioCollector { onStreamFinished: panel.uptime = this.text.trim() }
    }
    Process {
        id: brightnessProcess
        command: ["light", "-G"]
        stdout: StdioCollector { onStreamFinished: panel.brightness = parseFloat(this.text) / 100 || 0 }
    }
    // Dragging sends many values: apply the latest one at most every 40 ms
    Timer {
        id: brightnessTimer
        interval: 40
        onTriggered: Quickshell.execDetached(["light", "-S", String(Math.round(panel.brightness * 100))])
    }

    Rectangle {
        anchors.fill: parent
        radius: 10
        color: ColorLoader.getColor("bg")
        border.color: ColorLoader.getColor("accent")
        border.width: 2

        Column {
            anchors.fill: parent
            anchors.margins: 18
            spacing: 14

            Item {
                width: parent.width
                height: 34

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: panel.uptime
                    color: ColorLoader.alpha("fg", 0.7)
                    font.pixelSize: 13
                    font.family: "Rubik"
                }
                Row {
                    anchors.right: parent.right
                    spacing: 8
                    GlyphButton { icon: "󰏘"; onClicked: Panels.toggle("theme-switcher") }
                    GlyphButton { icon: "󰐥"; onClicked: Panels.toggle("powermenu") }
                }
            }

            Grid {
                id: tiles
                columns: 2
                spacing: 10
                readonly property real tileWidth: (parent.width - spacing) / 2

                Tile {
                    width: tiles.tileWidth
                    clickable: false
                    icon: panel.wifiName ? "󰤨" : "󰤮"
                    label: "Wi-Fi"
                    status: panel.wifiName || "Disconnected"
                    active: panel.wifiName !== ""
                }
                Tile {
                    readonly property bool on: panel.adapter?.enabled ?? false
                    readonly property var device: panel.adapter?.devices.values.find(d => d.connected) ?? null
                    width: tiles.tileWidth
                    icon: on ? "󰂯" : "󰂲"
                    label: "Bluetooth"
                    status: !on ? "Off" : device ? device.name : "On"
                    active: on
                    onClicked: if (panel.adapter) panel.adapter.enabled = !on
                }
                Tile {
                    width: tiles.tileWidth
                    icon: Dnd.active ? "󰂛" : "󰂚"
                    label: "Do not disturb"
                    status: Dnd.active ? "Notifications paused" : "Off"
                    active: Dnd.active
                    onClicked: Dnd.toggle()
                }
                Tile {
                    readonly property bool live: panel.mic?.audio ? !panel.mic.audio.muted : false
                    width: tiles.tileWidth
                    icon: live ? "󰍬" : "󰍭"
                    label: "Microphone"
                    status: live ? "On" : "Muted"
                    active: live
                    onClicked: if (panel.mic?.audio) panel.mic.audio.muted = live
                }
            }

            LevelSlider {
                width: parent.width
                icon: dimmed ? "󰝟" : "󰕾"
                value: panel.sink?.audio?.volume ?? 0
                dimmed: panel.sink?.audio?.muted ?? true
                onMoved: v => {
                    if (!panel.sink?.audio) return;
                    panel.sink.audio.muted = false;
                    panel.sink.audio.volume = v;
                }
                onIconClicked: if (panel.sink?.audio) panel.sink.audio.muted = !panel.sink.audio.muted
            }

            LevelSlider {
                width: parent.width
                icon: "󰃟"
                value: panel.brightness
                minimum: 0.05 // never a fully black screen
                onMoved: v => { panel.brightness = v; brightnessTimer.start(); }
            }

            Rectangle {
                width: parent.width
                height: 84
                radius: 10
                color: ColorLoader.alpha("fg", 0.08)

                ClippingRectangle {
                    id: cover
                    x: 12
                    anchors.verticalCenter: parent.verticalCenter
                    width: 60
                    height: 60
                    radius: 8
                    color: ColorLoader.alpha("fg", 0.1)

                    Text {
                        anchors.centerIn: parent
                        text: "󰝚"
                        color: ColorLoader.getColor("accent")
                        font.pixelSize: 24
                        font.family: "FiraCode Nerd Font"
                    }
                    Image {
                        anchors.fill: parent
                        source: panel.player?.trackArtUrl ?? ""
                        sourceSize: Qt.size(120, 120)
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: cover.right
                    anchors.right: controls.left
                    anchors.margins: 12
                    spacing: 4

                    Text {
                        width: parent.width
                        text: panel.player?.trackTitle || "Nothing playing"
                        textFormat: Text.PlainText
                        color: ColorLoader.getColor("fg")
                        font.pixelSize: 13
                        font.family: "Rubik"
                        font.weight: Font.Medium
                        elide: Text.ElideRight
                    }
                    Text {
                        width: parent.width
                        visible: text !== ""
                        text: panel.player?.trackArtist ?? ""
                        textFormat: Text.PlainText
                        color: ColorLoader.alpha("fg", 0.65)
                        font.pixelSize: 11
                        font.family: "Rubik"
                        elide: Text.ElideRight
                    }
                }

                Row {
                    id: controls
                    visible: panel.player !== null
                    width: visible ? implicitWidth : 0
                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 6

                    GlyphButton { icon: "󰒮"; enabled: panel.player?.canGoPrevious ?? false; onClicked: panel.player.previous() }
                    GlyphButton { icon: panel.player?.isPlaying ? "󰏤" : "󰐊"; primary: true; enabled: panel.player?.canTogglePlaying ?? false; onClicked: panel.player.togglePlaying() }
                    GlyphButton { icon: "󰒭"; enabled: panel.player?.canGoNext ?? false; onClicked: panel.player.next() }
                }
            }
        }
    }
}
