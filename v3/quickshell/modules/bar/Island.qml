import QtQuick
import QtQuick.Layouts
import "../../theme"

// Isla flotante de la barra; los modulos van adentro, sin fondo propio.
Squircle {
    id: root

    default property alias content: row.data
    property real uiScale: 1.0
    property real hPadding: 4 * uiScale

    implicitWidth: row.implicitWidth + hPadding * 2
    implicitHeight: 34 * uiScale
    color: Colors.glass
    strokeWidth: 0.5
    strokeColor: Colors.outline

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 2 * root.uiScale
    }
}
