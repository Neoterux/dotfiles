import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import Quickshell.Bluetooth
import "../../theme"
import "../drawer"

// Icono de bluetooth -- solo se muestra si hay un adaptador disponible.
// Click: toggle on/off. El popup lista los dispositivos conectados.
IconButton {
    id: root

    required property var panelWindow
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool available: adapter !== null
    readonly property bool btEnabled: available && adapter.enabled

    visible: available
    icon: root.connectedDevices.length > 0 ? "\u{f00b1}" : "\u{f00af}"
    active: btEnabled

    onLeftClicked: root.expanded = !root.expanded
    onRightClicked: {
        if (root.adapter)
            root.adapter.enabled = !root.adapter.enabled;
    }

    property bool expanded: false
    engaged: root.expanded

    // Solo escanear activamente (visible a otros y buscando dispositivos
    // nuevos) mientras el drawer esta abierto -- mismo criterio que el
    // escaneo de wifi en NetworkStatus.qml, no tiene sentido gastar radio
    // si nadie esta mirando la lista.
    onExpandedChanged: {
        if (root.adapter) {
            root.adapter.discovering = root.expanded && root.btEnabled;
            root.adapter.discoverable = root.expanded && root.btEnabled;
        }
    }

    readonly property var connectedDevices: root.adapter ? root.adapter.devices.values.filter(d => d.connected) : []
    readonly property var pairedDevices: root.adapter ? root.adapter.devices.values.filter(d => !d.connected && d.paired) : []
    readonly property var availableDevices: root.adapter ? root.adapter.devices.values.filter(d => !d.connected && !d.paired) : []

    Drawer {
        anchorItem: root
        panelWindow: root.panelWindow
        uiScale: root.uiScale
        shown: root.expanded
        // Se abre al pasar el mouse, igual que el reloj: el puente
        // hover->expanded vive en Drawer.qml (ver `hoverOpen` ahi).
        hoverOpen: true
        hoverSource: root
        onOpenRequested: root.expanded = true
        onCloseRequested: root.expanded = false
        // ESC lo cierra sin tener que mover el mouse. No se vuelve a
        // abrir solo: el puente de hover dispara por CAMBIO de estado,
        // asi que hay que salir y volver a entrar.
        onEscapePressed: root.expanded = false

        ColumnLayout {
            // `width` explicito, no `Layout.preferredWidth`: el padre
            // directo (`inner` en Drawer.qml) es un Item plano, no un
            // Layout, asi que ese attached property no hace nada -- sin
            // esto, cada fila queda con un ancho distinto segun su propio
            // contenido y los ActionChip terminan aplastados/recortados.
            width: 320 * root.uiScale
            spacing: 12 * root.uiScale

            RowLayout {
                Layout.fillWidth: true
                spacing: 8 * root.uiScale

                UiText {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    text: root.adapter ? root.adapter.name : "Bluetooth"
                    font.pixelSize: 14 * root.uiScale
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                }

                Toggle {
                    uiScale: root.uiScale
                    enabled: root.available
                    checked: root.btEnabled
                    onToggled: root.adapter.enabled = !root.adapter.enabled
                }
            }

            RowLayout {
                Layout.fillWidth: true
                visible: root.btEnabled
                spacing: 14 * root.uiScale

                UiText {
                    text: (root.adapter && root.adapter.discovering) ? "Buscando dispositivos…" : "Visible y detectable"
                    opacity: 0.5
                    font.pixelSize: 10 * root.uiScale
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                visible: root.btEnabled
                spacing: 10 * root.uiScale

                BluetoothDeviceSection {
                    uiScale: root.uiScale
                    title: "Conectados"
                    devices: root.connectedDevices
                }

                BluetoothDeviceSection {
                    uiScale: root.uiScale
                    title: "Emparejados"
                    devices: root.pairedDevices
                }

                BluetoothDeviceSection {
                    uiScale: root.uiScale
                    title: "Disponibles"
                    devices: root.availableDevices
                }

                UiText {
                    visible: root.adapter && root.adapter.devices.values.length === 0
                    text: root.adapter && root.adapter.discovering ? "buscando..." : "sin dispositivos"
                    opacity: 0.5
                    font.pixelSize: 12 * root.uiScale
                }
            }

            UiText {
                visible: !root.btEnabled
                text: "Bluetooth desactivado"
                opacity: 0.5
                font.pixelSize: 12 * root.uiScale
            }
        }
    }
}
