import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Notifications
import "../../theme"
import "../drawer"
import "../notifications"

// Icono de campana + historial. Click izq abre/cierra el drawer, click
// der alterna "no molestar" (mismo patron que BluetoothButton: izq
// expande, der es el toggle rapido).
IconButton {
    id: root

    required property var panelWindow
    property bool expanded: false
    engaged: root.expanded

    // Via `NotificationState.count` y no `trackedNotifications.values`
    // directo: ese atajo se saltearia la traba de `suspended` y volveria
    // a hacer trabajo por cada dismiss() de "limpiar todo".
    readonly property int count: NotificationState.count

    // Tope de alto para la lista del historial, relativo a la pantalla de
    // esta barra y no un numero fijo (el shell corre en monitores de altos
    // distintos, ver shell.qml). Con muchas notificaciones el drawer crecia
    // sin limite hasta pasarse del borde de la pantalla: la mitad de abajo
    // -- incluido "limpiar todo" -- quedaba fuera de alcance.
    readonly property real listMaxHeight: (root.panelWindow && root.panelWindow.screen ? root.panelWindow.screen.height : 1080) * 0.6

    icon: NotificationState.doNotDisturb ? "\u{f0a91}" : "\u{f009c}"
    active: !NotificationState.doNotDisturb

    // El click sigue sirviendo para cerrarlo sin mover el mouse (se abre
    // solo al pasar por encima). Ya no hace falta la ventana de gracia
    // que tenia TrayItem: esa era para el click-afuera, que este drawer
    // dejo de usar al pasar a hover.
    onLeftClicked: root.expanded = !root.expanded
    onRightClicked: NotificationState.doNotDisturb = !NotificationState.doNotDisturb

    // Numerito con la cantidad, esquina superior derecha del icono --
    // mismo lugar/tamaño que un badge de notificaciones tipico.
    Rectangle {
        visible: root.count > 0
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 1 * root.uiScale
        anchors.rightMargin: 1 * root.uiScale
        width: Math.max(13 * root.uiScale, badgeText.implicitWidth + 6 * root.uiScale)
        height: 13 * root.uiScale
        radius: height / 2
        color: Colors.red

        UiText {
            id: badgeText
            anchors.centerIn: parent
            text: root.count > 9 ? "9+" : root.count
            color: Colors.textDark
            font.pixelSize: 9.5 * root.uiScale
            font.weight: Font.DemiBold
        }
    }

    Drawer {
        id: notifDrawer
        anchorItem: root
        panelWindow: root.panelWindow
        uiScale: root.uiScale
        shown: root.expanded
        // Se abre al pasar el mouse, igual que el reloj (puente en
        // Drawer.qml). Y por eso mismo ya NO lleva
        // `dismissOnClickOutside`: ese grab de entrada se activaria con
        // solo pasar el mouse por encima y se comeria clicks que no son
        // para el drawer -- justo el caso que la nota de CLAUDE.md marca
        // como el motivo de que los drawers por hover no lo usen. Sacar
        // el mouse ya lo cierra.
        hoverOpen: true
        hoverSource: root
        onOpenRequested: root.expanded = true
        onCloseRequested: root.expanded = false
        // ESC lo cierra sin tener que mover el mouse. No se vuelve a
        // abrir solo: el puente de hover dispara por CAMBIO de estado,
        // asi que hay que salir y volver a entrar.
        onEscapePressed: root.expanded = false

        ColumnLayout {
            // `width` explicito, no `Layout.preferredWidth` -- el padre
            // directo (`inner` en Drawer.qml) es un Item plano, no un
            // Layout, ese attached property no hace nada ahi (ver
            // NetworkStatus.qml/BluetoothButton.qml, mismo bug ya
            // encontrado y corregido antes).
            width: 340 * root.uiScale
            spacing: 10 * root.uiScale

            RowLayout {
                Layout.fillWidth: true
                spacing: 8 * root.uiScale

                UiText {
                    Layout.fillWidth: true
                    text: "Notificaciones"
                    font.pixelSize: 14 * root.uiScale
                    font.weight: Font.DemiBold
                }

                Toggle {
                    uiScale: root.uiScale
                    checked: NotificationState.doNotDisturb
                    onToggled: NotificationState.doNotDisturb = !NotificationState.doNotDisturb
                }
            }

            UiText {
                visible: NotificationState.doNotDisturb
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                text: "No molestar: las nuevas se guardan acá sin avisar"
                opacity: 0.5
                font.pixelSize: 10 * root.uiScale
                wrapMode: Text.WordWrap
            }

            // La lista va adentro de un Flickable con tope de alto: el
            // encabezado y "limpiar todo" quedan siempre a la vista pase lo
            // que pase con la cantidad de notificaciones (mismo arreglo que
            // los menus largos de bandeja, ver tray/TrayItem.qml).
            Item {
                visible: root.count > 0
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(list.implicitHeight, root.listMaxHeight)

                Flickable {
                    id: flick
                    anchors.fill: parent
                    contentWidth: width
                    contentHeight: list.implicitHeight
                    clip: true
                    interactive: contentHeight > height
                    boundsBehavior: Flickable.StopAtBounds

                    ColumnLayout {
                        id: list
                        width: flick.width
                        spacing: 6 * root.uiScale

                        Repeater {
                            // Atado a `visible` del drawer, no a
                            // `root.expanded`: `visible` se queda en true
                            // mientras corre la animacion de cierre, asi
                            // que la lista no se evapora a mitad del
                            // enrollado.
                            //
                            // Un PopupWindow oculto igual instancia a sus
                            // hijos, asi que sin esta compuerta el
                            // historial entero vivia desde el arranque del
                            // shell y para siempre -- y por dos, porque
                            // Bar.qml (y con el este modulo) se instancia
                            // una vez por monitor. Ahora se paga al abrir.
                            //
                            // Y como `history` solo se lee cuando el
                            // drawer esta a la vista, con el cerrado ni
                            // siquiera es dependencia del binding: las
                            // notificaciones que entran no reconstruyen
                            // nada.
                            model: notifDrawer.visible ? NotificationState.history : []

                            delegate: NotificationToast {
                                required property var modelData
                                Layout.fillWidth: true
                                uiScale: root.uiScale
                                notification: modelData
                                // Historial, no toast: sin animacion de
                                // entrada (ver NotificationToast.qml).
                                isPopupContext: false
                                // Solo `dismiss()`: destruye la
                                // notificacion, cualquier cosa que se le
                                // toque despues (p.ej. `tracked`) ya es
                                // sobre un objeto muerto.
                                onCloseRequested: modelData.dismiss()
                            }
                        }
                    }
                }

                // Indicador de scroll -- afuera del Flickable, si no seria
                // hijo del contentItem y scrollearia junto con la lista.
                Rectangle {
                    visible: flick.interactive
                    width: 3 * root.uiScale
                    height: Math.max(20 * root.uiScale, flick.height * (flick.height / flick.contentHeight))
                    x: parent.width - width
                    y: flick.contentHeight > 0 ? (flick.contentY / flick.contentHeight) * flick.height : 0
                    radius: width / 2
                    color: Colors.fg
                    opacity: 0.25
                }
            }

            UiText {
                visible: root.count === 0
                Layout.fillWidth: true
                text: "Sin notificaciones"
                opacity: 0.4
                font.pixelSize: 12 * root.uiScale
                horizontalAlignment: Text.AlignHCenter
            }

            ActionChip {
                visible: root.count > 0
                Layout.alignment: Qt.AlignHCenter
                uiScale: root.uiScale
                text: "Limpiar todo"
                tint: Colors.fg
                variant: "outline"
                onClicked: NotificationState.clearAll()
            }
        }
    }
}
