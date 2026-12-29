import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import QtQuick.Controls

import "../utils"

Rectangle {
    implicitHeight: parent.height
    implicitWidth: batteryLayout.implicitWidth

    property string chargingIcon: "󱐋"
    property string levelIcon: ""
    property bool charging: false
    property bool low: false
    property bool superlow: false
    property string batteryPercentage: ""

    color: "transparent"

    // Desktop machines have no battery
    visible: batteryPercentage !== ""

    RowLayout {
        id: batteryLayout
        anchors.verticalCenter: parent.verticalCenter
        spacing: 5

        Text {
            id: icon
            text: charging ? chargingIcon : levelIcon
            font.pixelSize: 16
            font.family: "Rubik"
            font.weight: Font.Medium
            color: charging ? ColorLoader.getColor("green") : low ? superlow ? ColorLoader.getColor("red") : ColorLoader.getColor("yellow") : ColorLoader.getColor("fg")
            Layout.alignment: Qt.AlignVCenter
            Layout.topMargin: 4
        }

        Text {
            text: batteryPercentage
            font.pixelSize: 13
            font.family: "Rubik"
            font.weight: Font.Medium
            color: icon.color
            Layout.alignment: Qt.AlignVCenter
            Layout.topMargin: 4
        }

    }

    Process {
        id: batteryProcess
        command: ["upower", "--monitor"]
        running: true

        stdout: SplitParser {
            onRead: (data) => {
                batteryNum.running = true
                batteryIcon.running = true
                batteryStatus.running = true
            }
        }
    }

    Process {
        id: batteryIcon
        command: ["/home/shui/.config/quickshell/script/battery.sh", "icon"]
        running: true

        stdout: StdioCollector {
            onStreamFinished: levelIcon = this.text.trim()
        }
    }

    Process {
        id: batteryNum
        command: ["/home/shui/.config/quickshell/script/battery.sh", "num"]
        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                var percentageStr = this.text.trim()
                batteryPercentage = percentageStr ? percentageStr + "%" : ""
                var percentageInt = parseInt(percentageStr)
                low = percentageInt < 20
                superlow = percentageInt < 10
            }
        }
    }

    Process {
        id: batteryStatus
        command: ["/home/shui/.config/quickshell/script/battery.sh", "charging"]
        running: true

        stdout: StdioCollector {
            onStreamFinished: charging = this.text.trim() === "Charging"
        }
    }
}
