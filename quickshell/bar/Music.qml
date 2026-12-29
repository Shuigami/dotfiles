import QtQuick
import Quickshell.Services.Mpris

import "../utils/"

// Current track; click to play/pause
Item {
    id: music

    readonly property var player: {
        var players = Mpris.players.values;
        return players.find(p => p.isPlaying) ?? players.find(p => p.trackTitle) ?? null;
    }
    readonly property bool playing: player?.isPlaying ?? false
    readonly property string title: player?.trackTitle ?? ""

    visible: title !== ""
    implicitWidth: content.width

    Row {
        id: content
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 2
        spacing: 8

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: music.playing ? "󰝚" : "󰏤"
            color: ColorLoader.getColor("accent")
            font.pixelSize: 14
            scale: mouseArea.containsMouse ? 1.3 : 1
            Behavior on scale { Bounce {} }
            font.family: "Rubik"
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, 320)
            text: music.player?.trackArtist ? music.title + "  ·  " + music.player.trackArtist : music.title
            textFormat: Text.PlainText
            color: mouseArea.containsMouse ? ColorLoader.getColor("accent") : ColorLoader.alpha("fg", music.playing ? 0.9 : 0.55)
            Behavior on color { Fade {} }
            font.pixelSize: 13
            font.family: "Rubik"
            elide: Text.ElideRight
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: if (music.player?.canTogglePlaying) music.player.togglePlaying()
    }
}
