import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../drawer"

// Mandos DualSense conectados; en grande en el drawer. Sin mandos no ocupa lugar.
Pill {
    id: root

    required property var panelWindow
    property bool expanded: false

    bg: Colors.bg
    fg: Colors.fg
    interactive: true
    visible: DualSenses.pads.length > 0
    onVisibleChanged: if (!visible) root.expanded = false

    Repeater {
        model: DualSenses.pads

        delegate: RowLayout {
            id: entry
            required property var modelData
            required property int index
            readonly property bool charging: DualSenses.charging(entry.modelData)
            spacing: 5 * root.uiScale

            Item {
                visible: entry.index > 0
                implicitWidth: 4 * root.uiScale
            }

            DualSenseSprite {
                compact: true
                px: Math.max(1, Math.round(root.uiScale))
                light: DualSenses.detail(entry.modelData).light
                edition: DualSenses.edition(entry.modelData)
            }

            Text {
                text: (entry.charging ? "\u{f0e7} " : "") + Math.round(entry.modelData.percentage * 100) + "%" // nf-fa-bolt
                color: entry.charging ? Colors.statusUp : entry.modelData.percentage <= 0.15 ? Colors.statusDown : Colors.fg
                font.family: Colors.fontFamily
                font.pixelSize: root.fontPixelSize
            }
        }
    }

    onLeftClicked: root.expanded = !root.expanded
    onExpandedChanged: if (root.expanded) DualSenses.refresh()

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

        RowLayout {
            spacing: 24 * root.uiScale

            Repeater {
                model: DualSenses.pads

                delegate: ColumnLayout {
                    id: card
                    required property var modelData
                    readonly property var detail: DualSenses.detail(card.modelData)
                    readonly property int player: DualSenses.playerNumber(card.modelData)
                    spacing: 3 * root.uiScale

                    DualSenseSprite {
                        id: pad
                        Layout.bottomMargin: 8 * root.uiScale
                        Layout.alignment: Qt.AlignHCenter
                        px: Math.max(2, Math.round(5 * root.uiScale))
                        level: card.modelData.percentage
                        charging: DualSenses.charging(card.modelData)
                        light: card.detail.light
                        players: card.detail.players
                        edition: DualSenses.edition(card.modelData)

                        Timer {
                            interval: 600
                            repeat: true
                            running: root.expanded && pad.charging
                            onTriggered: pad.blink = !pad.blink
                            onRunningChanged: if (!running) pad.blink = false
                        }
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: pad.edition.name || "DualSense"
                        color: Colors.fg
                        font.family: Colors.fontFamily
                        font.pixelSize: 13 * root.uiScale
                        font.bold: true
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: (card.player > 0 ? "Jugador " + card.player + " \u00b7 " : "") + pad.percent + "% \u00b7 " + DualSenses.stateText(card.modelData) + " \u00b7 " + (card.detail.wireless ? "Bluetooth" : "USB")
                        color: Colors.fg
                        opacity: 0.6
                        font.family: Colors.fontFamily
                        font.pixelSize: 11 * root.uiScale
                    }
                }
            }
        }
    }
}
