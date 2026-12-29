import QtQuick

// Shared feel of hover movements: quick, with a slight overshoot
NumberAnimation {
    duration: 200
    easing.type: Easing.OutBack
    easing.overshoot: 2.2
}
