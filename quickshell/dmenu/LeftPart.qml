import Quickshell
import Quickshell.Widgets
import QtQuick
import QtQuick.Controls
import "../utils"

Item {
    id: leftPartRoot
    property alias filterText: inputField.text

    function focusSearch() { inputField.forceActiveFocus(); }

    anchors {
        left: parent.left
        top: parent.top
        bottom: parent.bottom
    }
    implicitWidth: parent.width / 2

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    ClippingRectangle {
        anchors.fill: parent
        anchors.margins: 12
        radius: 8
        color: ColorLoader.getColor("bg")

        Image {
            anchors.fill: parent
            source: ThemeLoader.wallpaper(ThemeLoader.currentTheme)
            sourceSize.height: 540
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }

        // Keeps the text readable on any wallpaper
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.0; color: ColorLoader.alpha("bg", 0.25) }
                GradientStop { position: 0.45; color: ColorLoader.alpha("bg", 0.45) }
                GradientStop { position: 1.0; color: ColorLoader.alpha("bg", 0.95) }
            }
        }

        Column {
            anchors {
                left: parent.left
                right: parent.right
                bottom: parent.bottom
                margins: 20
            }
            spacing: 4

            Text {
                text: Qt.formatDateTime(clock.date, "HH:mm")
                color: ColorLoader.getColor("fg")
                font.pixelSize: 64
                font.family: "Rubik"
                font.weight: Font.Medium
            }

            Text {
                text: Qt.formatDateTime(clock.date, "dddd d MMMM")
                color: ColorLoader.getColor("accent")
                font.pixelSize: 18
                font.family: "Rubik"
                font.weight: Font.Medium
                bottomPadding: 16
            }

            TextField {
                id: inputField
                width: parent.width
                height: 48

                placeholderText: "Search, calculate..."
                placeholderTextColor: ColorLoader.alpha("fg", 0.6)
                font.pixelSize: 16
                font.family: "Rubik"
                font.weight: Font.Medium
                leftPadding: 16
                rightPadding: 16
                verticalAlignment: TextInput.AlignVCenter

                color: ColorLoader.getColor("fg")
                selectionColor: ColorLoader.getColor("accent")
                selectedTextColor: ColorLoader.getColor("bg")

                background: Rectangle {
                    color: ColorLoader.alpha("bg", 0.9)
                    border.color: ColorLoader.getColor("accent")
                    border.width: 2
                    radius: 8
                }

                focus: true
            }
        }
    }
}
