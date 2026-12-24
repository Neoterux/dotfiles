import QtQuick
import "../../theme"

// Boton chico de los drawers. "filled": accion principal, solida.
// "outline": secundaria, solo con un tinte suave.
Item {
    id: root

    property real uiScale: 1.0
    property string text: ""
    property color tint: Colors.accent
    property string variant: "filled"
    readonly property bool filled: variant === "filled"

    signal clicked

    implicitWidth: label.implicitWidth + 22 * uiScale
    implicitHeight: 26 * uiScale

    scale: mouseArea.pressed ? 0.93 : 1
    Behavior on scale { Spring { easing.bezierCurve: Motion.bouncy; duration: 380 } }

    Squircle {
        anchors.fill: parent
        color: root.filled ? (mouseArea.containsMouse ? Qt.lighter(root.tint, 1.12) : root.tint) : Qt.rgba(root.tint.r, root.tint.g, root.tint.b, mouseArea.containsMouse ? 0.26 : 0.14)

        Behavior on color {
            ColorAnimation { duration: 120 }
        }
    }

    UiText {
        id: label
        anchors.centerIn: parent
        text: root.text
        color: root.filled ? Colors.textDark : root.tint
        font.pixelSize: 11.5 * root.uiScale
        font.weight: Font.DemiBold
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
