import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import QtQuick.Layouts
import QtQuick
import QtQuick.Controls
import Qt5Compat.GraphicalEffects
import "../utils"

FloatingWindow {
    id: themeSwitcherWindow
    implicitWidth: 1000
    implicitHeight: 300
    title: "theme-switcher"
    color: "transparent"

    visible: false

    property var themes: ThemeLoader.getThemes()

    onVisibleChanged: {
        typed = "";
        if (visible) themeList.positionToCurrentTheme();
        else Panels.close("theme-switcher");
    }

    // Typing a name jumps to the first theme that matches
    property string typed: ""

    function jumpTo(text) {
        typed = text;
        typedTimer.restart();
        var name = t => t.name.replace(/[-_]/g, " ");
        var found = themes.find(t => name(t).startsWith(text)) ?? themes.find(t => name(t).includes(text));
        if (found) ThemeLoader.setTheme(found.name);
    }

    Timer {
        id: typedTimer
        interval: 1500
        onTriggered: themeSwitcherWindow.typed = ""
    }

    Connections {
        target: Panels
        function onCurrentChanged() { themeSwitcherWindow.visible = Panels.current === "theme-switcher"; }
    }

    Rectangle {
        id: frameRect
        anchors.fill: parent
        radius: 10
        // Compose the background color once to reuse in gradients
        property color bgColor: ColorLoader.getColor("opacity-normal") + ColorLoader.getColor("bg").substring(1)
        color: bgColor
        border.color: ColorLoader.getColor("accent")
        border.width: 2

        focus: true
        Keys.onPressed: event => {
            if (/^[a-z0-9 ]$/i.test(event.text)) themeSwitcherWindow.jumpTo(themeSwitcherWindow.typed + event.text.toLowerCase());
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 4
            z: 20
            visible: themeSwitcherWindow.typed !== ""
            text: themeSwitcherWindow.typed
            color: ColorLoader.getColor("accent")
            font.pixelSize: 13
            font.family: "Rubik"
        }

        ListView {
            id: themeList
            anchors {
                top: parent.top
                bottom: parent.bottom
                left: parent.left
                right: parent.right
                margins: 12
            }
            spacing: 12
            clip: true
            highlightMoveDuration: 80
            orientation: ListView.Horizontal
            model: themes
            ScrollBar.horizontal: ScrollBar { }

            highlightRangeMode: ListView.StrictlyEnforceRange
            preferredHighlightBegin: width / 2 - (currentItem ? currentItem.width / 2 : 125)
            preferredHighlightEnd: width / 2 + (currentItem ? currentItem.width / 2 : 125)
            snapMode: ListView.SnapToItem

            Component.onCompleted: {
                if (ThemeLoader.themesLoaded) {
                    positionToCurrentTheme();
                }
            }

            function positionToCurrentTheme() {
                const currentTheme = ThemeLoader.getTheme()
                if (currentTheme === null || currentTheme === undefined) {
                    return
                }
                const currentThemeName = currentTheme.name
                const m = themeList.model
                const len = m && m.length !== undefined ? m.length : themeList.count
                for (var i = 0; i < len; i++) {
                    const item = m && m.length !== undefined ? m[i] : null
                    const name = item ? item.name : null
                    if (name === currentThemeName) {
                        themeList.currentIndex = i
                        themeList.positionViewAtIndex(i, ListView.Center)
                        break
                    }
                }
            }

            LinearGradient {
                anchors { left: themeList.left; top: themeList.top; bottom: themeList.bottom }
                width: 100
                z: 10
                visible: themeList.contentX > 0
                start: Qt.point(0, 0)
                end: Qt.point(width, 0)
                gradient: Gradient {
                    GradientStop { position: 0.0; color: frameRect.bgColor }
                    GradientStop { position: 1.0; color: Qt.rgba(frameRect.bgColor.r, frameRect.bgColor.g, frameRect.bgColor.b, 0) }
                }
            }

            LinearGradient {
                anchors { right: themeList.right; top: themeList.top; bottom: themeList.bottom }
                width: 100
                z: 10
                visible: themeList.contentX + themeList.width < themeList.contentWidth - 1
                start: Qt.point(0, 0)
                end: Qt.point(width, 0)
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Qt.rgba(frameRect.bgColor.r, frameRect.bgColor.g, frameRect.bgColor.b, 0) }
                    GradientStop { position: 1.0; color: frameRect.bgColor }
                }
            }

            delegate: Item {
                width: 250
                implicitHeight: parent ? parent.height : 0

                property var isSelected: ThemeLoader.getTheme()?.name == modelData.name

                onIsSelectedChanged: {
                    if (isSelected) {
                        themeList.currentIndex = index
                    }
                }

                ClippingRectangle {
                    id: thumbnail
                    anchors {
                        top: parent.top
                        left: parent.left
                        right: parent.right
                        bottom: label.top
                        topMargin: 12
                        bottomMargin: 6
                    }
                    radius: 8
                    color: ColorLoader.getColor("desactive")
                    opacity: isSelected || itemArea.containsMouse ? 1 : 0.6
                    border.color: isSelected ? ColorLoader.getColor("accent") : "transparent"
                    border.width: 3

                    Behavior on opacity { NumberAnimation { duration: 150 } }

                    Image {
                        anchors.fill: parent
                        source: ThemeLoader.wallpaper(modelData.name)
                        sourceSize.height: 300
                        fillMode: Image.PreserveAspectCrop
                        scale: itemArea.containsMouse ? 1.1 : 1
                        Behavior on scale { NumberAnimation { duration: 350; easing.type: Easing.OutCubic } }
                        asynchronous: true
                    }
                }

                Text {
                    id: label
                    anchors {
                        left: parent.left
                        right: parent.right
                        bottom: parent.bottom
                        bottomMargin: 30
                    }
                    height: 24
                    text: modelData.name.replace(/[-_]/g, " ")
                    color: isSelected || itemArea.containsMouse ? ColorLoader.getColor("accent") : ColorLoader.getColor("fg")
                    Behavior on color { Fade {} }
                    font.pixelSize: 15
                    font.family: "Rubik"
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: Text.AlignHCenter
                }

                FileView {
                    id: palette
                    path: modelData.path + "/colors.txt"
                    readonly property var colors: ["bg", "fg", "accent", "desactive", "red"].map(key =>
                        (text().match(new RegExp("^" + key + ": *(#[0-9a-fA-F]{6})", "m")) ?? [])[1] ?? "transparent")
                }

                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 12
                    spacing: itemArea.containsMouse ? 11 : 6
                    Behavior on spacing { Bounce {} }

                    Repeater {
                        model: palette.colors
                        Rectangle {
                            required property color modelData
                            width: 12
                            height: 12
                            radius: 6
                            color: modelData
                            border.color: ColorLoader.alpha("fg", 0.4)
                            border.width: 1
                        }
                    }
                }

                MouseArea {
                    id: itemArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: ThemeLoader.setTheme(modelData.name)
                }
            }
        }

        Connections {
            target: ThemeLoader
            function onThemeLoadingCompleted() {
                themeList.positionToCurrentTheme();
            }
        }
    }

    Shortcut {
        sequence: "Left"
        onActivated: {
            if (themeList.currentIndex > 0) {
                themeList.currentIndex--;
            } else {
                themeList.currentIndex = themes.length - 1;
            }

            themeList.positionViewAtIndex(themeList.currentIndex, ListView.Center);
            ThemeLoader.setTheme(themes[themeList.currentIndex].name);
        }
    }

    Shortcut {
        sequence: "Right"
        onActivated: {
            if (themeList.currentIndex < themeList.count - 1) {
                themeList.currentIndex++;
            } else {
                themeList.currentIndex = 0;
            }

            themeList.positionViewAtIndex(themeList.currentIndex, ListView.Center);
            ThemeLoader.setTheme(themes[themeList.currentIndex].name);
        }
    }

    Shortcut {
        sequence: "Escape"
        onActivated: {
            Panels.close("theme-switcher");
        }
    }
}
