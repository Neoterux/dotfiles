import QtQuick
import QtQuick.Layouts
import "../../theme"

// Modulo de la barra, dentro de una Island. Los hijos directos van a su
// RowLayout interno; el alto tiene que entrar en el de la isla (34*uiScale).
Item {
    id: root

    default property alias content: layout.data
    property color bg: "transparent"
    property color fg: Colors.fg
    property bool interactive: false
    // Resaltada mientras su drawer esta abierto.
    property bool engaged: false
    property real hPadding: 11 * uiScale
    property real uiScale: 1.0
    readonly property int fontPixelSize: Math.round(13 * uiScale)
    readonly property int iconPixelSize: Math.round(15 * uiScale)

    property bool hoverable: false
    readonly property bool hovered: hoverArea.containsMouse

    signal leftClicked
    signal rightClicked
    signal wheelUp
    signal wheelDown
    signal entered
    signal exited

    implicitHeight: 26 * uiScale
    implicitWidth: layout.implicitWidth + hPadding * 2

    // Detras del contenido (el resaltado de Workspaces).
    property alias backdrop: backdrop.data
    property alias contentX: layout.x
    readonly property real press: root.interactive && hoverArea.pressed ? 0.94 : 1
    property real pressScale: root.press
    Behavior on pressScale { Spring { easing.bezierCurve: Motion.bouncy; duration: 380 } }

    Squircle {
        anchors.fill: parent
        visible: color.a > 0
        scale: root.pressScale
        color: root.engaged || (root.hovered && root.interactive) ? Colors.surfaceHover : root.bg

        Behavior on color {
            ColorAnimation { duration: 180; easing.type: Easing.OutCubic }
        }
    }

    Item {
        id: backdrop
        anchors.fill: parent
    }

    RowLayout {
        id: layout
        scale: root.pressScale
        anchors.centerIn: parent
        spacing: 6 * root.uiScale
    }

    MouseArea {
        id: hoverArea
        anchors.fill: parent
        enabled: root.interactive || root.hoverable
        hoverEnabled: root.hoverable
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: root.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton)
                root.rightClicked();
            else
                root.leftClicked();
        }
        onWheel: wheel => {
            if (wheel.angleDelta.y > 0)
                root.wheelUp();
            else if (wheel.angleDelta.y < 0)
                root.wheelDown();
        }
        onEntered: root.entered()
        onExited: root.exited()
    }
}
