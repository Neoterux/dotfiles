import QtQuick
import QtQuick.Layouts
import "../../theme"

// Tarjeta de cada metrica de PerformanceTab: titulo + RingGauge.
Squircle {
    id: root

    property real uiScale: 1.0
    property string label: ""
    default property alias content: inner.data

    implicitWidth: inner.implicitWidth + 28 * uiScale
    implicitHeight: inner.implicitHeight + 26 * uiScale
    radius: 22 * uiScale
    color: Colors.surface

    ColumnLayout {
        id: inner
        anchors.centerIn: parent
        spacing: 8 * root.uiScale

        UiText {
            Layout.alignment: Qt.AlignHCenter
            text: root.label
            color: Colors.fgMuted
            font.pixelSize: 12 * root.uiScale
            font.weight: Font.DemiBold
        }
    }
}
