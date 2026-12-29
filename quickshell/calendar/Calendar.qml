import QtQuick
import Quickshell

import "../utils"
import "../quick-settings"
import "month.js" as Month

PanelFrame {
    id: panel
    name: "calendar"
    implicitWidth: 320
    implicitHeight: 350

    property int monthOffset: 0
    readonly property date shown: new Date(clock.date.getFullYear(), clock.date.getMonth() + monthOffset, 1)

    onVisibleChanged: monthOffset = 0

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Shortcut { sequence: "Left"; onActivated: panel.monthOffset-- }
    Shortcut { sequence: "Right"; onActivated: panel.monthOffset++ }

    Rectangle {
        anchors.fill: parent
        radius: 10
        color: ColorLoader.getColor("bg")
        border.color: ColorLoader.getColor("accent")
        border.width: 2

        MouseArea {
            anchors.fill: parent
            onWheel: wheel => panel.monthOffset += wheel.angleDelta.y > 0 ? -1 : 1
        }

        Column {
            anchors.centerIn: parent
            width: 280
            spacing: 10

            Item {
                width: parent.width
                height: 34

                GlyphButton { icon: "󰅁"; onClicked: panel.monthOffset-- }
                Text {
                    anchors.centerIn: parent
                    text: Qt.formatDate(panel.shown, "MMMM yyyy")
                    color: panel.monthOffset === 0 ? ColorLoader.getColor("accent") : ColorLoader.getColor("fg")
                    font.pixelSize: 16
                    font.family: "Rubik"
                    font.weight: Font.Medium

                    // Back to the current month
                    MouseArea { anchors.fill: parent; onClicked: panel.monthOffset = 0 }
                }
                GlyphButton { anchors.right: parent.right; icon: "󰅂"; onClicked: panel.monthOffset++ }
            }

            Grid {
                columns: 7

                Repeater {
                    model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
                    Text {
                        required property string modelData
                        width: 40
                        height: 26
                        horizontalAlignment: Text.AlignHCenter
                        text: modelData
                        color: ColorLoader.alpha("fg", 0.5)
                        font.pixelSize: 12
                        font.family: "Rubik"
                    }
                }

                Repeater {
                    model: Month.monthGrid(panel.shown.getFullYear(), panel.shown.getMonth(), clock.date)
                    Item {
                        id: cell
                        required property var modelData
                        width: 40
                        height: 38

                        HoverHandler { id: dayHover }

                        Rectangle {
                            anchors.centerIn: parent
                            width: 32
                            height: 32
                            radius: 16
                            color: cell.modelData.isToday ? ColorLoader.getColor("accent") : ColorLoader.alpha("fg", 0.15)
                            scale: dayHover.hovered ? 1.12 : cell.modelData.isToday ? 1 : 0
                            Behavior on scale { Bounce {} }
                        }
                        Text {
                            anchors.centerIn: parent
                            text: cell.modelData.day
                            color: cell.modelData.isToday ? ColorLoader.getColor("bg") : ColorLoader.alpha("fg", cell.modelData.inMonth ? 1 : 0.3)
                            font.pixelSize: 14
                            font.family: "Rubik"
                        }
                    }
                }
            }
        }
    }
}
