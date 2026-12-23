import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../drawer"

// CPU, RAM y red en la barra; en grande en el drawer.
Pill {
    id: root

    required property var panelWindow
    property bool expanded: false

    bg: Colors.bg
    fg: Colors.fg
    interactive: true

    function pct(v) {
        return Math.round(v * 100) + "%";
    }

    // En 1920 px el mini grafico de red choca con el reloj: quedan los numeros.
    readonly property bool roomy: root.panelWindow && root.panelWindow.width / root.uiScale >= 2200

    // Ancho fijo para que la barra no salte al cambiar de digitos.
    TextMetrics {
        id: pctMetrics
        font.family: Colors.fontFamily
        font.pixelSize: root.fontPixelSize
        text: "99%"
    }

    TextMetrics {
        id: rateMetrics
        font.family: Colors.fontFamily
        font.pixelSize: 10 * root.uiScale
        text: "\u2193 9.9M"
    }

    component Rate: Text {
        property string arrow
        property real rate: 0
        Layout.preferredWidth: rateMetrics.advanceWidth
        text: arrow + NetUsage.fmtShort(rate).padStart(5)
        font: rateMetrics.font
        lineHeight: 0.9
    }

    // Inline y no Repeater: el Repeater recrearia los Canvas en cada muestra.
    component Segment: RowLayout {
        id: seg
        property string icon
        property color tint
        property var history: []
        property Component graph: Sparkline {
            history: seg.history
            historyLen: SysUsage.historyLen
            color: seg.tint
            lineWidth: Math.max(1, 1.2 * root.uiScale)
        }
        property real value: 0
        spacing: 4 * root.uiScale

        Text {
            text: seg.icon
            color: seg.tint
            font.family: Colors.fontFamily
            font.pixelSize: root.fontPixelSize
        }

        Rectangle {
            implicitWidth: 46 * root.uiScale
            implicitHeight: 14 * root.uiScale
            radius: 3 * root.uiScale
            color: Qt.rgba(Colors.fg.r, Colors.fg.g, Colors.fg.b, 0.08)

            Loader {
                anchors.fill: parent
                anchors.margins: 1
                sourceComponent: seg.graph
            }
        }

        Text {
            Layout.preferredWidth: pctMetrics.advanceWidth
            horizontalAlignment: Text.AlignRight
            text: root.pct(seg.value)
            color: root.fg
            font.family: Colors.fontFamily
            font.pixelSize: root.fontPixelSize
        }
    }

    component Card: ColumnLayout {
        id: card
        property string title
        property color tint
        property var history: []
        property Component graph: Sparkline {
            history: card.history
            historyLen: SysUsage.historyLen
            color: card.tint
            lineWidth: 1.6 * root.uiScale
            fillAlpha: 0.16
        }
        property real value: 0
        property string valueText: root.pct(card.value)
        property string detail
        spacing: 6 * root.uiScale

        RowLayout {
            spacing: 8 * root.uiScale

            Text {
                text: card.title
                color: card.tint
                font.family: Colors.fontFamily
                font.pixelSize: 12 * root.uiScale
                font.bold: true
            }

            Text {
                text: card.valueText
                color: Colors.fg
                font.family: Colors.fontFamily
                font.pixelSize: 12 * root.uiScale
                font.bold: true
            }

            Text {
                Layout.fillWidth: true
                text: card.detail
                color: Colors.fg
                opacity: 0.55
                font.family: Colors.fontFamily
                font.pixelSize: 11 * root.uiScale
                horizontalAlignment: Text.AlignRight
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitWidth: 300 * root.uiScale
            implicitHeight: 56 * root.uiScale
            radius: 8 * root.uiScale
            color: Qt.rgba(Colors.fg.r, Colors.fg.g, Colors.fg.b, 0.06)

            Loader {
                anchors.fill: parent
                anchors.margins: 4 * root.uiScale
                sourceComponent: card.graph
            }
        }
    }

    Segment {
        // nf-fa-microchip
        icon: "\u{f2db}"
        tint: Colors.cpu
        history: SysUsage.cpuHistory
        value: SysUsage.cpu
    }

    Item {
        implicitWidth: 4 * root.uiScale
    }

    Segment {
        // nf-md-memory
        icon: "\u{f035b}"
        tint: Colors.memory
        value: SysUsage.mem
        graph: StackedGraph {
            history: SysUsage.memPartsHistory
            historyLen: SysUsage.historyLen
            tints: Colors.memoryParts
            ceiling: SysUsage.memTotalGiB
        }
    }

    Item {
        visible: NetRoute.online
        implicitWidth: 4 * root.uiScale
    }

    Rectangle {
        visible: NetRoute.online && root.roomy
        implicitWidth: 46 * root.uiScale
        implicitHeight: 14 * root.uiScale
        radius: 3 * root.uiScale
        color: Qt.rgba(Colors.fg.r, Colors.fg.g, Colors.fg.b, 0.08)

        NetGraph {
            anchors.fill: parent
            anchors.margins: 1
            lineWidth: Math.max(1, 1.2 * root.uiScale)
        }
    }

    ColumnLayout {
        visible: NetRoute.online
        spacing: 0

        Rate {
            arrow: "\u2193"
            rate: NetUsage.down
            color: Colors.netDown
        }
        Rate {
            arrow: "\u2191"
            rate: NetUsage.up
            color: Colors.netUp
        }
    }

    onLeftClicked: root.expanded = !root.expanded

    Drawer {
        anchorItem: root
        panelWindow: root.panelWindow
        uiScale: root.uiScale
        shown: root.expanded
        hoverOpen: true
        hoverSource: root
        onOpenRequested: root.expanded = true
        onCloseRequested: root.expanded = false
        onEscapePressed: root.expanded = false

        ColumnLayout {
            spacing: 12 * root.uiScale

            Card {
                Layout.fillWidth: true
                title: "CPU"
                tint: Colors.cpu
                history: SysUsage.cpuHistory
                value: SysUsage.cpu
            }

            Card {
                Layout.fillWidth: true
                title: "RAM"
                tint: Colors.memory
                value: SysUsage.mem
                graph: StackedGraph {
                    history: SysUsage.memPartsHistory
                    historyLen: SysUsage.historyLen
                    tints: Colors.memoryParts
                    ceiling: SysUsage.memTotalGiB
                    minBand: 1
                }
                detail: SysUsage.memUsedGiB.toFixed(1) + " / " + SysUsage.memTotalGiB.toFixed(1) + " GiB" + (SysUsage.swapTotalGiB > 0 ? "  ·  swap " + SysUsage.swapUsedGiB.toFixed(1) + " / " + SysUsage.swapTotalGiB.toFixed(1) + " GiB" : "")
            }

            MemoryBreakdown {
                Layout.fillWidth: true
                Layout.topMargin: -4 * root.uiScale
                uiScale: root.uiScale
            }

            Card {
                visible: NetRoute.online
                Layout.fillWidth: true
                title: "RED"
                tint: Colors.netDown
                valueText: NetUsage.linkMbps > 0 ? (NetUsage.linkUse * 100).toFixed(1) + "% del enlace" : ""
                graph: NetGraph {
                    lineWidth: 1.6 * root.uiScale
                }
                detail: NetUsage.iface + (NetUsage.linkMbps > 0 ? " \u00b7 " + (NetUsage.linkMbps >= 1000 ? NetUsage.linkMbps / 1000 + " Gbps" : NetUsage.linkMbps + " Mbps") : "")
            }

            NetBreakdown {
                visible: NetRoute.online
                Layout.fillWidth: true
                Layout.topMargin: -4 * root.uiScale
                uiScale: root.uiScale
            }

            Text {
                text: "ultimos " + (SysUsage.historyLen * SysUsage.interval / 1000) + "s · cada " + SysUsage.interval / 1000 + "s" + (NetRoute.online ? " \u00b7 grafico de red hasta " + NetUsage.fmt(NetUsage.ceiling, "B/s") : "")
                color: Colors.fg
                opacity: 0.4
                font.family: Colors.fontFamily
                font.pixelSize: 10 * root.uiScale
            }
        }
    }
}
