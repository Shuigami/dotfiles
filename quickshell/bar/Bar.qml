import QtQuick
import Quickshell

import "../utils"

FloatingWindow {
    id: bar
    title: "bar"

    color: "transparent"
    implicitHeight: 50
    implicitWidth: 1920

    Rectangle {
        anchors.fill: parent
        anchors {
            leftMargin: 60
            topMargin: -8
            rightMargin: 60
            bottomMargin: 0
        }
        
        radius: 8
        color: ColorLoader.getColor("opacity-normal") + ColorLoader.getColor("bg").substring(1)

        Canvas {
            width: 12
            height: 12
            anchors.right: parent.left
            anchors.top: parent.top
            anchors.topMargin: 8

            property color baseColor: parent.color
            onBaseColorChanged: requestPaint()

            onPaint: {
                var ctx = getContext("2d");
                ctx.clearRect(0,0,width,height);
                ctx.fillStyle = baseColor;

                ctx.beginPath();
                ctx.moveTo(width, 0);
                ctx.lineTo(0,0);
                ctx.arc(0, height, width, -Math.PI/2, 0, false);
                ctx.closePath();
                ctx.fill();
            }
        }

        Canvas {
            width: 12
            height: 12
            anchors.left: parent.right
            anchors.top: parent.top
            anchors.topMargin: 8

            property color baseColor: parent.color
            onBaseColorChanged: requestPaint()

            onPaint: {
                var ctx = getContext("2d");
                ctx.clearRect(0,0,width,height);
                ctx.fillStyle = baseColor;

                ctx.beginPath();
                ctx.moveTo(0, 0);
                ctx.arc(width, height, width, Math.PI, 1.5*Math.PI, false);
                ctx.lineTo(0,0);
                ctx.closePath();
                ctx.fill();
            }
        }

        Workspaces { id: workspaces }

        Music {
            anchors {
                left: workspaces.right
                leftMargin: 22
                top: parent.top
                bottom: parent.bottom
            }
        }

        Clock {}

        RightWrapper {}
    }
}
