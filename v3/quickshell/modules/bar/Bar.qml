import QtQuick
import QtQuick.Layouts
import Quickshell.Services.SystemTray
import "../../theme"
import "../tray"

// Barra de islas flotantes: izquierda, reloj y derecha.
Item {
    id: root

    // Factor de escala de este monitor (ver shell.qml).
    property real uiScale: 1.0
    required property var panelWindow

    // Lugar libre entre el reloj y la derecha: si no alcanza, se van las temperaturas extra.
    readonly property real spare: {
        const others = [padsIsland, trayIsland, toolsIsland].reduce((sum, i) => sum + (i.visible ? i.width + 6 * root.uiScale : 0), 0);
        return (root.width / 2 - clockIsland.width / 2 - others) / root.uiScale - 14 - 200 - 60 * TempSensors.barEntries.length;
    }

    RowLayout {
        anchors.left: parent.left
        anchors.leftMargin: 8 * root.uiScale
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6 * root.uiScale

        Island {
            uiScale: root.uiScale

            Launcher { uiScale: root.uiScale; panelWindow: root.panelWindow }
            Workspaces { uiScale: root.uiScale; panelWindow: root.panelWindow }
            PageIndicator { uiScale: root.uiScale; panelWindow: root.panelWindow }
            WorkspaceLayout { uiScale: root.uiScale; panelWindow: root.panelWindow }
        }
    }

    Island {
        id: clockIsland
        anchors.centerIn: parent
        uiScale: root.uiScale

        Clock { uiScale: root.uiScale; panelWindow: root.panelWindow }
    }

    RowLayout {
        anchors.right: parent.right
        anchors.rightMargin: 8 * root.uiScale
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6 * root.uiScale

        Island {
            uiScale: root.uiScale

            Usage { uiScale: root.uiScale; panelWindow: root.panelWindow }
            Temps { uiScale: root.uiScale; panelWindow: root.panelWindow; brief: root.spare < 0 }
        }

        Island {
            id: padsIsland
            visible: DualSenses.pads.length > 0
            uiScale: root.uiScale

            DualSense { uiScale: root.uiScale; panelWindow: root.panelWindow }
        }

        Island {
            id: trayIsland
            visible: SystemTray.items.values.length > 0
            uiScale: root.uiScale

            SystemTrayRow { uiScale: root.uiScale; panelWindow: root.panelWindow }
        }

        Island {
            id: toolsIsland
            uiScale: root.uiScale

            Volume { id: volume; uiScale: root.uiScale; panelWindow: root.panelWindow }
            Backlight { uiScale: root.uiScale }
            NetworkStatus { id: networkStatus; uiScale: root.uiScale; panelWindow: root.panelWindow }
            BluetoothButton { id: bluetoothButton; uiScale: root.uiScale; panelWindow: root.panelWindow }
            NotificationCenter { id: notificationCenter; uiScale: root.uiScale; panelWindow: root.panelWindow }
            Terminal { uiScale: root.uiScale }
            Processes { uiScale: root.uiScale }
            PowerMenu { id: powerMenu; uiScale: root.uiScale; panelWindow: root.panelWindow }
        }
    }

    // Botones vecinos con drawer: abrir uno cierra los otros, si no se superponen.
    Repeater {
        model: [volume, networkStatus, bluetoothButton, notificationCenter, powerMenu]

        delegate: Item {
            id: owner
            required property var modelData

            Connections {
                target: owner.modelData
                function onExpandedChanged() {
                    if (owner.modelData.expanded)
                        root.closeOtherDrawers(owner.modelData);
                }
            }
        }
    }

    function closeOtherDrawers(keepOpen) {
        for (const o of [volume, networkStatus, bluetoothButton, notificationCenter, powerMenu]) {
            if (o !== keepOpen)
                o.expanded = false;
        }
    }
}
