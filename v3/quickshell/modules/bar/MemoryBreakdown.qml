import QtQuick
import QtQuick.Layouts
import "../../theme"

// Desglose de la RAM usada: la barra entera es SysUsage.memUsedGiB.
ColumnLayout {
    id: root

    property real uiScale: 1.0
    readonly property var parts: SysUsage.memParts
    readonly property var names: ["Programas", "Kernel", "GPU", "Drivers y reserva"]
    readonly property var tints: Colors.memoryParts

    spacing: 8 * root.uiScale

    function fmt(gib) {
        return gib >= 1 ? gib.toFixed(1) + "GiB" : Math.round(gib * 1024) + "MiB";
    }

    Rectangle {
        id: track
        Layout.fillWidth: true
        Layout.preferredHeight: 8 * root.uiScale
        radius: 3 * root.uiScale
        color: Colors.track

        Row {
            Repeater {
                model: 4
                Rectangle {
                    required property int index
                    width: SysUsage.memUsedGiB > 0 ? track.width * root.parts[index] / SysUsage.memUsedGiB : 0
                    height: track.height
                    topLeftRadius: index === 0 ? track.radius : 0
                    bottomLeftRadius: topLeftRadius
                    topRightRadius: index === 3 ? track.radius : 0
                    bottomRightRadius: topRightRadius
                    color: root.tints[index]
                }
            }
        }
    }

    GridLayout {
        Layout.fillWidth: true
        columns: 2
        columnSpacing: 16 * root.uiScale
        rowSpacing: 4 * root.uiScale

        Repeater {
            model: 4
            RowLayout {
                id: entry
                required property int index
                Layout.fillWidth: true
                spacing: 6 * root.uiScale

                Rectangle {
                    implicitWidth: 8 * root.uiScale
                    implicitHeight: implicitWidth
                    radius: width / 2
                    color: root.tints[entry.index]
                }
                UiText {
                    Layout.fillWidth: true
                    text: root.names[entry.index]
                    font.pixelSize: 11 * root.uiScale
                }
                UiText {
                    text: root.fmt(root.parts[entry.index])
                    opacity: 0.7
                    font.pixelSize: 11 * root.uiScale
                }
            }
        }
    }

    UiText {
        visible: SysUsage.zramDataGiB > 0
        text: "RAM física: " + root.fmt(SysUsage.memPhysicalGiB) + " (" + Math.round(SysUsage.memPhysicalGiB / SysUsage.memTotalGiB * 100) + "%) · swap: " + root.fmt(SysUsage.zramDataGiB) + " en " + root.fmt(SysUsage.zramPoolGiB)
        opacity: 0.55
        font.pixelSize: 10 * root.uiScale
    }

    UiText {
        text: "Caché de disco y GPU (liberable): " + root.fmt(SysUsage.memCacheGiB)
        opacity: 0.55
        font.pixelSize: 10 * root.uiScale
    }
}
