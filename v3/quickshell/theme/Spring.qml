import QtQuick

// `Behavior on x { Spring {} }`
NumberAnimation {
    duration: 460
    easing.type: Easing.Bezier
    easing.bezierCurve: Motion.spring
}
