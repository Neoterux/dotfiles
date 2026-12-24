import QtQuick
import "../../theme"

// Interruptor on/off de los drawers.
Item {
    id: root

    property real uiScale: 1.0
    property bool checked: false
    signal toggled

    implicitWidth: 36 * uiScale
    implicitHeight: 20 * uiScale
    opacity: enabled ? 1 : 0.4

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Colors.track
    }

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Colors.accent
        opacity: root.checked ? 1 : 0

        Behavior on opacity {
            NumberAnimation { duration: 220 }
        }
    }

    Rectangle {
        readonly property real inset: 3 * root.uiScale
        // Se estira al apretarla, como la de iOS.
        width: (area.pressed ? 18 : 14) * root.uiScale
        height: 14 * root.uiScale
        radius: height / 2
        anchors.verticalCenter: parent.verticalCenter
        color: root.checked ? Colors.textDark : Colors.fg
        x: root.checked ? parent.width - width - inset : inset

        Behavior on x {
            Spring { duration: 380 }
        }
        Behavior on width { Spring { duration: 300 } }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }
}
