import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../drawer"

// CPU, RAM y red: numeros en la barra, graficos en el drawer.
Pill {
    id: root

    required property var panelWindow
    property bool expanded: false
    engaged: root.expanded

    fg: Colors.fg
    interactive: true

    function pct(v) {
        return Math.round(v * 100) + "%";
    }

    // Ancho fijo para que la barra no salte al cambiar de digitos.
    TextMetrics {
        id: pctMetrics
        font: pctSample.font
        text: "99%"
    }

    UiText {
        id: pctSample
        visible: false
        font.pixelSize: root.fontPixelSize
    }

    component Segment: RowLayout {
        id: seg
        property string icon
        property real value: 0
        spacing: 5 * root.uiScale

        UiIcon {
            text: seg.icon
            color: Colors.fgMuted
            font.pixelSize: root.iconPixelSize
        }

        UiText {
            Layout.preferredWidth: pctMetrics.advanceWidth
            horizontalAlignment: Text.AlignRight
            text: root.pct(seg.value)
            color: root.fg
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
        }
        property real value: 0
        property string valueText: root.pct(card.value)
        property string detail
        spacing: 6 * root.uiScale

        RowLayout {
            spacing: 8 * root.uiScale

            UiText {
                text: card.title
                color: Colors.fgMuted
                font.pixelSize: 12 * root.uiScale
                font.weight: Font.DemiBold
            }

            UiText {
                text: card.valueText
                font.pixelSize: 15 * root.uiScale
                font.weight: Font.DemiBold
            }

            UiText {
                Layout.fillWidth: true
                text: card.detail
                opacity: 0.55
                font.pixelSize: 11 * root.uiScale
                horizontalAlignment: Text.AlignRight
            }
        }

        Squircle {
            Layout.fillWidth: true
            implicitWidth: 320 * root.uiScale
            implicitHeight: 60 * root.uiScale
            radius: 15 * root.uiScale
            color: Colors.surface

            Loader {
                anchors.fill: parent
                anchors.margins: 4 * root.uiScale
                sourceComponent: card.graph
            }
        }
    }

    Segment {
        icon: "\u{f4bc}"
        value: SysUsage.cpu
    }

    Item {
        implicitWidth: 4 * root.uiScale
    }

    Segment {
        icon: "\u{efc5}"
        value: SysUsage.mem
    }

    Item {
        visible: NetRoute.online
        implicitWidth: 4 * root.uiScale
    }

    ColumnLayout {
        visible: NetRoute.online
        spacing: -1

        NetRate {
            uiScale: root.uiScale
            arrow: "\u2193"
            rate: NetUsage.down
            color: Colors.netDown
        }
        NetRate {
            uiScale: root.uiScale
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
                title: "Red"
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

            UiText {
                text: "Últimos " + (SysUsage.historyLen * SysUsage.interval / 1000) + "s · cada " + SysUsage.interval / 1000 + "s" + (NetRoute.online ? " \u00b7 gráfico de red hasta " + NetUsage.fmt(NetUsage.ceiling, "B/s") : "")
                opacity: 0.4
                font.pixelSize: 10 * root.uiScale
            }
        }
    }
}
