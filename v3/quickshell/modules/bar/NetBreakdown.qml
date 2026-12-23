import QtQuick
import QtQuick.Layouts
import "../../theme"

// Leyenda del grafico de red, con el uso del enlace y los totales.
ColumnLayout {
    id: root

    property real uiScale: 1.0

    spacing: 4 * root.uiScale

    component Direction: RowLayout {
        id: dir
        property string arrow
        property color tint
        property real rate: 0
        property real total: 0
        Layout.fillWidth: true
        spacing: 6 * root.uiScale

        Text {
            text: dir.arrow
            color: dir.tint
            font.family: Colors.fontFamily
            font.pixelSize: 12 * root.uiScale
            font.bold: true
        }
        Text {
            text: NetUsage.fmt(dir.rate, "B/s")
            color: Colors.fg
            font.family: Colors.fontFamily
            font.pixelSize: 11 * root.uiScale
        }
        Text {
            Layout.fillWidth: true
            text: (dir.rate * 8 / 1e6).toFixed(1) + " Mbps"
            color: Colors.fg
            opacity: 0.55
            font.family: Colors.fontFamily
            font.pixelSize: 11 * root.uiScale
        }
        Text {
            text: "total " + NetUsage.fmt(dir.total, "B")
            color: Colors.fg
            opacity: 0.55
            font.family: Colors.fontFamily
            font.pixelSize: 11 * root.uiScale
        }
    }

    Direction {
        arrow: "\u2193"
        tint: Colors.netDown
        rate: NetUsage.down
        total: NetUsage.totalDown
    }

    Direction {
        arrow: "\u2191"
        tint: Colors.netUp
        rate: NetUsage.up
        total: NetUsage.totalUp
    }
}
