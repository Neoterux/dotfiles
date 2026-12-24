import QtQuick
import QtQuick.Layouts
import "../../theme"

// Tarjeta neutra del dashboard. El ancho lo fija quien la usa; el alto sale del contenido.
Squircle {
    id: root

    property real uiScale: 1.0
    default property alias content: inner.data

    implicitWidth: inner.implicitWidth + 32 * uiScale
    implicitHeight: inner.implicitHeight + 32 * uiScale
    radius: 22 * uiScale
    color: Colors.surface

    ColumnLayout {
        id: inner
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 16 * root.uiScale
        spacing: 10 * root.uiScale
    }
}
