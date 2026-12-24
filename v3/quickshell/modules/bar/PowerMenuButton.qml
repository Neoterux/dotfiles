import QtQuick
import QtQuick.Layouts
import "../../theme"

// Boton del PowerMenu. Con `needsConfirm`, el primer click solo lo "arma".
ColumnLayout {
    id: root

    property real uiScale: 1.0
    property string icon: ""
    property string label: ""
    property bool needsConfirm: false
    property bool armed: false

    signal arm
    signal activated

    spacing: 8 * uiScale

    Squircle {
        Layout.preferredWidth: 58 * root.uiScale
        Layout.preferredHeight: 58 * root.uiScale
        Layout.alignment: Qt.AlignHCenter
        scale: hoverArea.pressed ? 0.9 : (hoverArea.containsMouse ? 1.06 : 1)
        color: root.armed ? Colors.red : (hoverArea.containsMouse ? Colors.surfaceHover : Colors.surface)

        Behavior on scale { Spring { easing.bezierCurve: Motion.bouncy; duration: 420 } }
        Behavior on color {
            ColorAnimation { duration: 140 }
        }

        UiIcon {
            anchors.centerIn: parent
            text: root.icon
            color: root.armed ? Colors.textDark : Colors.fg
            font.pixelSize: 23 * root.uiScale
        }

        MouseArea {
            id: hoverArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (!root.needsConfirm || root.armed)
                    root.activated();
                else
                    root.arm();
            }
        }
    }

    UiText {
        Layout.alignment: Qt.AlignHCenter
        text: root.armed ? "¿Seguro?" : root.label
        color: root.armed ? Colors.red : Colors.fgMuted
        font.pixelSize: 11.5 * root.uiScale
        font.weight: root.armed ? Font.DemiBold : Font.Normal
    }
}
