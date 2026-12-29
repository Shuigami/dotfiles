import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Controls

import "../utils"
import "ranking.js" as Ranking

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

    // Re-ranks the list and goes back to the top
    function refresh() {
        filteredApps = Ranking.rank(DesktopEntries.applications.values, store.usage, filterText, Date.now());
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
        highlightMoveDuration: 80
        currentIndex: selectedIndex
        model: filteredApps
        ScrollBar.vertical: ScrollBar { }

        delegate: Item {
            width: ListView.view.width
            height: 44

            Rectangle {
                anchors.fill: parent
                radius: 6
                color: index === selectedIndex ? ColorLoader.getColor("accent") : "transparent"
            }

            Row {
                anchors.fill: parent
                anchors.leftMargin: 8
                anchors.rightMargin: 8
                spacing: 12
                anchors.verticalCenter: parent.verticalCenter

                Image {
                    id: appIcon
                    width: 32; height: 32
                    sourceSize: Qt.size(64, 64)
                    asynchronous: true
                    fillMode: Image.PreserveAspectFit
                    source: iconSource(modelData.icon)
                    visible: source != ""
                    anchors.verticalCenter: parent.verticalCenter
                }

                Rectangle {
                    width: 32; height: 32; radius: 6
                    color: "transparent"
                    border.color: ColorLoader.getColor("fg")
                    visible: !appIcon.visible
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    height: parent.height
                    anchors.leftMargin: 40
                    text: modelData.name
                    color: index === selectedIndex ? ColorLoader.getColor("bg") : ColorLoader.getColor("fg")
                    font.pixelSize: 16
                    font.family: "Rubik"
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                    verticalAlignment: Text.AlignVCenter
                    width: parent.width - 32 - 12
                }
            }
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                // Movement, not entry: opening under the pointer keeps the top app selected
                onPositionChanged: selectedIndex = index
                onClicked: { launchAt(index); }
            }
        }
    }

    signal launched()

    function launchAt(idx) {
        var app = filteredApps[idx];
        if (!app) return false;
        store.usage = Ranking.recordLaunch(store.usage, app.id, Date.now());
        usageFile.writeAdapter();
        if (app.runInTerminal) Quickshell.execDetached(["alacritty", "-e", ...app.command]);
        else app.execute();
        launched();
        return true;
    }

    function launchCurrent() { return launchAt(selectedIndex); }
}
