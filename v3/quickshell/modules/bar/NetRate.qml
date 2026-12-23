import QtQuick
import QtQuick.Layouts
import "../../theme"

// Una velocidad de la barra ("↓ 1.2M"), de ancho fijo para que no salte.
Text {
    id: root

    property real uiScale: 1.0
    property string arrow
    property real rate: 0

    Layout.preferredWidth: metrics.advanceWidth
    text: root.arrow + NetUsage.fmtShort(root.rate).padStart(5)
    font.family: Colors.fontFamily
    font.pixelSize: 10 * root.uiScale
    lineHeight: 0.9

    TextMetrics {
        id: metrics
        font: root.font
        text: "\u2193 9.9M"
    }
}
