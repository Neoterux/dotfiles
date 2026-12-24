import QtQuick
import QtQuick.Layouts
import "../../theme"
import "../drawer"

// Temperaturas en la barra; el drawer lista todos los sensores.
Pill {
    id: root

    required property var panelWindow
    property bool expanded: false
    engaged: root.expanded
    // Solo CPU y GPU; el resto sigue en el drawer.
    property bool brief: false

    fg: Colors.fg
    interactive: true
    visible: TempSensors.barEntries.length > 0

    function tempColor(s) {
        if (isNaN(s.celsius))
            return Colors.fg;
        if (s.celsius >= s.hot)
            return Colors.statusDown;
        if (s.celsius >= s.warn)
            return Colors.statusDegraded;
        return Colors.fg;
    }

    function tempText(s) {
        return isNaN(s.celsius) ? "—" : s.celsius + "°";
    }

    Repeater {
        model: root.brief ? TempSensors.barEntries.slice(0, 2) : TempSensors.barEntries

        delegate: RowLayout {
            id: entry
            required property var modelData
            required property int index
            spacing: 4 * root.uiScale
            Layout.leftMargin: entry.index > 0 ? 5 * root.uiScale : 0

            UiIcon {
                text: entry.modelData.icon
                color: Colors.fgMuted
                font.pixelSize: root.iconPixelSize
            }

            Row {
                Repeater {
                    model: entry.modelData.sensors

                    delegate: UiText {
                        id: value
                        required property var modelData
                        required property int index
                        text: (value.index > 0 ? "/" : "") + root.tempText(value.modelData)
                        color: root.tempColor(value.modelData)
                        font.pixelSize: root.fontPixelSize
                    }
                }
            }
        }
    }

    onLeftClicked: root.expanded = !root.expanded
    onExpandedChanged: TempSensors.detailViewers += root.expanded ? 1 : -1
    Component.onDestruction: if (root.expanded) TempSensors.detailViewers--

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
            spacing: 10 * root.uiScale

            UiText {
                text: "Temperaturas"
                font.pixelSize: 14 * root.uiScale
                font.weight: Font.DemiBold
            }

            Repeater {
                model: TempSensors.devices

                delegate: ColumnLayout {
                    id: device
                    required property var modelData
                    Layout.fillWidth: true
                    spacing: 3 * root.uiScale

                    RowLayout {
                        spacing: 6 * root.uiScale

                        UiText {
                            text: device.modelData.title
                            opacity: 0.85
                            font.pixelSize: 12 * root.uiScale
                            font.weight: Font.DemiBold
                        }

                        UiText {
                            text: device.modelData.subtitle
                            opacity: 0.4
                            font.pixelSize: 10 * root.uiScale
                        }
                    }

                    Repeater {
                        model: device.modelData.sensors

                        delegate: RowLayout {
                            id: row
                            required property var modelData
                            Layout.fillWidth: true
                            spacing: 16 * root.uiScale

                            UiText {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 140 * root.uiScale
                                text: row.modelData.label || "temp"
                                opacity: row.modelData.onBar ? 0.9 : 0.6
                                font.pixelSize: 12 * root.uiScale
                            }

                            UiText {
                                text: isNaN(row.modelData.celsius) ? "—" : row.modelData.celsius + " °C"
                                color: root.tempColor(row.modelData)
                                font.pixelSize: 12 * root.uiScale
                                font.weight: row.modelData.onBar ? Font.DemiBold : Font.Normal
                                horizontalAlignment: Text.AlignRight
                            }
                        }
                    }
                }
            }

            UiText {
                text: "CPU/GPU cada " + TempSensors.fastInterval / 1000 + "s · discos cada " + TempSensors.slowInterval / 1000 + "s"
                opacity: 0.4
                font.pixelSize: 10 * root.uiScale
            }
        }
    }
}
