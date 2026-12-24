import QtQuick
import "../../theme"

// Boton solo-icono: sin fondo propio, un fondo tenue al pasar el mouse.
Item {
    id: root

    property real uiScale: 1.0
    property string icon: ""
    property color iconColor: Colors.fg
    // Apagado: el icono se atenua.
    property bool active: true
    property real fontScale: 1

    property bool engaged: false
    implicitWidth: 28 * uiScale
    implicitHeight: 26 * uiScale

    // Lo usa el Drawer para abrirse por hover (ver `hoverSource` en
    // drawer/Drawer.qml) -- el mismo contrato que ya exponia Pill.
    readonly property bool hovered: mouseArea.containsMouse

    signal leftClicked
    signal rightClicked

    default property alias extraContent: extra.data

    property real pressScale: mouseArea.pressed ? 0.82 : 1
    Behavior on pressScale { Spring { easing.bezierCurve: Motion.bouncy; duration: 420 } }

    Squircle {
        anchors.fill: parent
        anchors.margins: 1 * root.uiScale
        visible: color.a > 0
        scale: root.pressScale
        color: mouseArea.containsMouse || root.engaged ? Colors.surfaceHover : "transparent"

        Behavior on color {
            ColorAnimation { duration: 180; easing.type: Easing.OutCubic }
        }
    }

    UiIcon {
        anchors.centerIn: parent
        scale: root.pressScale
        text: root.icon
        color: root.iconColor
        opacity: root.active ? 1 : 0.4
        font.pixelSize: 15 * root.uiScale * root.fontScale
    }

    // Contenedor para el contenido extra de cada instancia (p.ej. el
    // IconImage de un item de la bandeja). Tiene que llenar el boton: sin
    // esto queda 0x0 en la esquina y cualquier hijo con `centerIn: parent`
    // se dibuja fuera de la superficie de la barra (invisible).
    Item {
        id: extra
        anchors.fill: parent
        scale: root.pressScale
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton)
                root.rightClicked();
            else
                root.leftClicked();
        }
    }
}
