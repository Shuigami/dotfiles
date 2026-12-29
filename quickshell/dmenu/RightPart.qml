import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Controls

import "../utils"
import "ranking.js" as Ranking
import "calc.js" as Calc

Rectangle {
    anchors {
        right: parent.right
        top: parent.top
        bottom: parent.bottom
    }
    implicitWidth: parent.width / 2
    color: "transparent"

    property string filterText: ""
    property var filteredApps: []

    property int selectedIndex: 0
    onSelectedIndexChanged: appList.currentIndex = selectedIndex

    function clampSelection() {
        if (!filteredApps || filteredApps.length === 0) {
            selectedIndex = -1;
            return;
        }
        if (selectedIndex < 0) selectedIndex = 0;
        if (selectedIndex >= filteredApps.length) selectedIndex = filteredApps.length - 1;
        appList.currentIndex = selectedIndex;
        appList.positionViewAtIndex(selectedIndex, ListView.Contain);
    }

    function moveSelection(delta) {
        if (!filteredApps || filteredApps.length === 0) {
            selectedIndex = -1;
            return;
        }
        selectedIndex = Math.max(0, Math.min(filteredApps.length - 1, selectedIndex + delta));
        appList.currentIndex = selectedIndex;
        appList.positionViewAtIndex(selectedIndex, ListView.Contain);
    }

    PointerGuard { id: pointer }
    function resetPointer() { pointer.reset(); }

    // Re-ranks the list and goes back to the top
    function refresh() {
        var items = Ranking.rank(DesktopEntries.applications.values, store.usage, filterText, Date.now());
        var text = filterText.trim();
        var result = Calc.calculate(text);
        if (result !== null) {
            items.unshift({ kind: "calc", glyph: "󰃬", name: "= " + result, detail: "Enter to copy", value: String(result) });
        }
        if (text) {
            items.push({ kind: "web", glyph: "󰖟", name: text, detail: "Search the web", value: text });
        }
        filteredApps = items;
        selectedIndex = 0;
        clampSelection();
    }

    onFilterTextChanged: refresh()
    Component.onCompleted: refresh()

    Connections {
        target: DesktopEntries.applications
        function onValuesChanged() { refresh(); }
    }

    // How often and how recently each app was launched
    FileView {
        id: usageFile
        path: Quickshell.statePath("launcher.json")
        printErrors: false
        blockLoading: true
        onLoaded: refresh()

        JsonAdapter {
            id: store
            property var usage: ({})
        }
    }

    function iconSource(icon) {
        if (!icon) return "";
        return icon.startsWith("/") ? "file://" + icon : Quickshell.iconPath(icon, true);
    }

    // Scrollable list of apps with icons and names
    ListView {
        id: appList
        anchors {
            top: parent.top
            bottom: parent.bottom
            left: parent.left
            right: parent.right
            margins: 12
        }
        clip: true
        spacing: 6
        highlightMoveDuration: 130
        highlightResizeDuration: 0
        highlight: Rectangle {
            radius: 8
            color: ColorLoader.getColor("accent")
        }
        model: filteredApps
        ScrollBar.vertical: ScrollBar { }

        delegate: Item {
            width: ListView.view.width
            height: 50

            Row {
                anchors.fill: parent
                anchors.leftMargin: index === selectedIndex ? 16 : 8
                Behavior on anchors.leftMargin { Bounce {} }
                anchors.rightMargin: 8
                spacing: 12
                anchors.verticalCenter: parent.verticalCenter

                Image {
                    id: appIcon
                    scale: index === selectedIndex ? 1.12 : 1
                    Behavior on scale { Bounce {} }
                    width: 32; height: 32
                    sourceSize: Qt.size(64, 64)
                    asynchronous: true
                    fillMode: Image.PreserveAspectFit
                    source: iconSource(modelData.icon)
                    visible: source != ""
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    width: 32
                    anchors.verticalCenter: parent.verticalCenter
                    horizontalAlignment: Text.AlignHCenter
                    visible: !appIcon.visible
                    text: modelData.glyph ?? "󰘔"
                    color: index === selectedIndex ? ColorLoader.getColor("bg") : ColorLoader.getColor("accent")
                    font.pixelSize: 24
                    font.family: "FiraCode Nerd Font"
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 32 - 12
                    spacing: 1

                    Text {
                        width: parent.width
                        text: modelData.name
                        textFormat: Text.PlainText
                        color: index === selectedIndex ? ColorLoader.getColor("bg") : ColorLoader.getColor("fg")
                        Behavior on color { Fade {} }
                        font.pixelSize: 15
                        font.family: "Rubik"
                        font.weight: Font.Medium
                        elide: Text.ElideRight
                    }
                    Text {
                        width: parent.width
                        visible: text !== ""
                        text: modelData.detail ?? (modelData.genericName || modelData.comment || "")
                        textFormat: Text.PlainText
                        color: index === selectedIndex ? ColorLoader.alpha("bg", 0.75) : ColorLoader.alpha("fg", 0.55)
                        font.pixelSize: 11
                        font.family: "Rubik"
                        elide: Text.ElideRight
                    }
                }
            }
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                onPositionChanged: mouse => { if (pointer.moved(this, mouse)) selectedIndex = index; }
                onClicked: { launchAt(index); }
            }
        }
    }

    signal launched()

    function launchAt(idx) {
        var app = filteredApps[idx];
        if (!app) return false;
        if (app.kind === "calc") {
            Quickshell.clipboardText = app.value;
            launched();
            return true;
        }
        if (app.kind === "web") {
            Quickshell.execDetached(["xdg-open", "https://duckduckgo.com/?q=" + encodeURIComponent(app.value)]);
            launched();
            return true;
        }
        store.usage = Ranking.recordLaunch(store.usage, app.id, Date.now());
        usageFile.writeAdapter();
        if (app.runInTerminal) Quickshell.execDetached(["alacritty", "-e", ...app.command]);
        else app.execute();
        launched();
        return true;
    }

    function launchCurrent() { return launchAt(selectedIndex); }
}
