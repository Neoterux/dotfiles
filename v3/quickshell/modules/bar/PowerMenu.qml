import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import "../../theme"
import "../drawer"

// Menu de apagado: lock / logout / reboot / shutdown / suspend.
// IMPORTANTE: estas acciones son irreversibles/disruptivas -- por eso
// cada boton pide confirmacion (un segundo click) en vez de disparar
// directo, salvo "lock" que es inofensivo.
IconButton {
    id: root

    required property var panelWindow
    property bool expanded: false
    engaged: root.expanded
    property string armed: ""

    icon: "\u{f0425}"

    onLeftClicked: {
        root.expanded = !root.expanded;
        root.armed = "";
    }

    Process {
        id: lockProc
        command: ["hyprlock"]
    }

    Process {
        id: logoutProc
        command: ["hyprctl", "dispatch", "hl.dsp.exit()"]
    }

    Process {
        id: rebootProc
        command: ["systemctl", "reboot"]
    }

    Process {
        id: poweroffProc
        command: ["systemctl", "poweroff"]
    }

    Process {
        id: suspendProc
        command: ["systemctl", "suspend"]
    }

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

        RowLayout {
            spacing: 10 * root.uiScale

            PowerMenuButton {
                uiScale: root.uiScale
                icon: "\u{f0341}"
                label: "Bloquear"
                onActivated: {
                    lockProc.startDetached();
                    root.expanded = false;
                }
            }

            PowerMenuButton {
                uiScale: root.uiScale
                icon: "\u{f0343}"
                label: "Salir"
                needsConfirm: true
                armed: root.armed === "logout"
                onArm: root.armed = "logout"
                onActivated: {
                    logoutProc.startDetached();
                    root.expanded = false;
                }
            }

            PowerMenuButton {
                uiScale: root.uiScale
                icon: "\u{f0709}"
                label: "Reiniciar"
                needsConfirm: true
                armed: root.armed === "reboot"
                onArm: root.armed = "reboot"
                onActivated: {
                    rebootProc.startDetached();
                    root.expanded = false;
                }
            }

            PowerMenuButton {
                uiScale: root.uiScale
                icon: "\u{f0594}"
                label: "Suspender"
                onActivated: {
                    suspendProc.startDetached();
                    root.expanded = false;
                }
            }

            PowerMenuButton {
                uiScale: root.uiScale
                icon: "\u{f0425}"
                label: "Apagar"
                needsConfirm: true
                armed: root.armed === "poweroff"
                onArm: root.armed = "poweroff"
                onActivated: {
                    poweroffProc.startDetached();
                    root.expanded = false;
                }
            }
        }
    }
}
