import QtQuick
import "../../theme"

// Barra deslizable gruesa para los drawers; `value` va de 0 a 1.
Item {
    id: root

    property real uiScale: 1.0
    implicitWidth: 180 * uiScale
    implicitHeight: 26 * uiScale

    property real value: 0.5
    property color trackColor: Colors.track
    property color fillColor: Colors.accent

    signal moved(real value)

    // Lo mira el Drawer (`hoverHold`) para no cerrarse a mitad del arrastre.
    readonly property bool pressed: sliderMouse.pressed

    readonly property real gap: 4 * uiScale
    // Al arrastrar sigue al mouse; los cambios de afuera (rueda) se deslizan.
    property real shown: Math.max(0, Math.min(1, value))
    Behavior on shown {
        enabled: !root.pressed
        Spring { easing.bezierCurve: Motion.smooth; duration: 260 }
    }
    readonly property real handleX: (width - handle.width) * shown

    function setFromX(x) {
        const v = Math.max(0, Math.min(1, (x - handle.width / 2) / (root.width - handle.width)));
        root.value = v;
        root.moved(v);
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: Math.max(0, root.handleX - root.gap)
        height: 14 * root.uiScale
        radius: height / 2
        topRightRadius: 3 * root.uiScale
        bottomRightRadius: 3 * root.uiScale
        color: root.fillColor
    }

    Rectangle {
        id: handle
        anchors.verticalCenter: parent.verticalCenter
        x: root.handleX
        width: 4 * root.uiScale
        height: (root.pressed ? 26 : 22) * root.uiScale
        radius: width / 2
        color: Colors.fg

        Behavior on height {
            Spring { easing.bezierCurve: Motion.bouncy; duration: 360 }
        }
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        x: root.handleX + handle.width + root.gap
        width: Math.max(0, root.width - x)
        height: 14 * root.uiScale
        radius: height / 2
        topLeftRadius: 3 * root.uiScale
        bottomLeftRadius: 3 * root.uiScale
        color: root.trackColor
    }

    MouseArea {
        id: sliderMouse
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onPressed: mouse => root.setFromX(mouse.x)
        onPositionChanged: mouse => {
            if (pressed)
                root.setFromX(mouse.x);
        }
    }
}
