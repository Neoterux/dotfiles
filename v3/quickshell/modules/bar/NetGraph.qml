import QtQuick
import "../../theme"

// Bajada (con relleno) y subida (solo linea) sobre la misma escala.
Item {
    id: root

    property real lineWidth: 1.2

    Sparkline {
        anchors.fill: parent
        history: NetUsage.downHistory.map(v => v / NetUsage.ceiling)
        historyLen: SysUsage.historyLen
        color: Colors.netDown
        lineWidth: root.lineWidth
    }

    Sparkline {
        anchors.fill: parent
        history: NetUsage.upHistory.map(v => v / NetUsage.ceiling)
        historyLen: SysUsage.historyLen
        color: Colors.netUp
        lineWidth: root.lineWidth
        fillAlpha: 0
    }
}
