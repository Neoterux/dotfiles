import QtQuick
import QtQuick.Layouts
import "../../theme"

// Una velocidad de la barra, de ancho fijo para que no salte.
RowLayout {
    id: root

    property real uiScale: 1.0
    property string arrow
    property real rate: 0
    property color color: Colors.fg

    spacing: 3 * root.uiScale

    UiText {
        text: root.arrow
        color: root.color
        font.pixelSize: value.font.pixelSize
        font.weight: Font.Bold
        lineHeight: 0.9
    }

    UiText {
        id: value
        Layout.preferredWidth: metrics.advanceWidth
        horizontalAlignment: Text.AlignRight
        text: NetUsage.fmtShort(root.rate)
        color: Colors.fgMuted
        font.pixelSize: Math.round(10 * root.uiScale)
        lineHeight: 0.9
    }

    TextMetrics {
        id: metrics
        font: value.font
        text: "9.9M"
    }
}
