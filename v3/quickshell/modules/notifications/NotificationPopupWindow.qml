import QtQuick
import Quickshell
import "../../theme"

// Ventana propia (PanelWindow) para los toasts de notificaciones nuevas,
// apilados arriba a la derecha. Solo se instancia una vez, en el monitor
// principal (ver shell.qml) -- mostrar toasts duplicados en cada monitor
// para algo tan efimero no vale la complejidad de rutearlos por foco/
// cursor.
PanelWindow {
    id: root

    property real uiScale: 1.0
    required property var panelScreen

    screen: panelScreen
    anchors {
        top: true
        right: true
    }
    margins {
        top: Math.round(10 * uiScale)
        right: 0
    }

    // Llega al borde de la pantalla para que los toasts entren y salgan por ahi.
    readonly property real side: Math.round(10 * uiScale)
    implicitWidth: 340 * uiScale + side * 2
    // Alto fijo: Hyprland anima cada cambio de tamaño de la ventana y deforma los toasts.
    implicitHeight: Math.max(640 * uiScale, col.height)
    mask: Region { item: col }
    color: "transparent"
    exclusiveZone: 0
    // Sin foco de teclado/mouse real -- son toasts informativos, no hay
    // nada que tipear aca. Los botones de accion/cerrar igual reciben
    // clicks normales (eso no depende de esto).
    focusable: false

    Column {
        id: col
        x: root.side
        width: 340 * root.uiScale
        spacing: 8 * root.uiScale

        move: Transition {
            Spring { properties: "y"; duration: 440 }
        }

        Repeater {
            // Con el array directo, cada salida recrea todos los toasts y vuelven a entrar.
            model: ScriptModel { values: NotificationState.popupIds }

            delegate: NotificationToast {
                id: toastDelegate
                required property var modelData

                width: col.width
                uiScale: root.uiScale
                notification: NotificationState.findTracked(modelData)
                visible: !!notification

                // El id sale del modelo recien cuando la animacion de
                // salida termino (`exited`), no cuando se decide que se
                // va: si se sacara antes, el Repeater destruiria el
                // delegate en el acto y no quedaria nada que animar.
                exiting: NotificationState.exitingIds.indexOf(toastDelegate.modelData) !== -1
                onExited: NotificationState.finishPopup(toastDelegate.modelData)
                onCloseRequested: NotificationState.dismissPopup(toastDelegate.modelData)
            }
        }
    }
}
