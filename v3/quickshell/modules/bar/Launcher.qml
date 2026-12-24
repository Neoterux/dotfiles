import QtQuick
import Quickshell
import Quickshell.Io
import "../../theme"
import "../launcher"

// Lanzador de aplicaciones nativo (ventana con buscador y lista de apps,
// ver AppLauncher.qml) en vez de solo invocar rofi a ciegas. Click
// izquierdo abre/cierra el popup; click derecho sigue abriendo rofi por
// si preferis ese flujo.
//
// El icono se escribe como escape unicode (\uXXXX) en vez de pegar el
// glifo directo: pegar el caracter del Nerd Font a mano termino guardando
// un string vacio mas de una vez durante la edicion de este archivo.
Pill {
    id: root
    fg: Colors.red
    hPadding: 8 * uiScale
    engaged: root.expanded
    hoverable: true
    interactive: true

    required property var panelWindow
    property bool expanded: false
    // La ventana (y su render thread) solo existe abierta o cerrandose.
    property bool panelLive: false
    onExpandedChanged: if (expanded) panelLive = true

    UiIcon {
        text: "\u{f08c7}"
        color: root.fg
        font.pixelSize: 18 * root.uiScale
    }

    Process {
        id: rofiProc
        command: ["rofi", "-show", "drun"]
    }

    onLeftClicked: root.expanded = !root.expanded
    onRightClicked: rofiProc.startDetached()

    LazyLoader {
        active: root.panelLive

        LauncherPanel {
            panelScreen: root.panelWindow.screen
            barWindow: root.panelWindow
            uiScale: root.uiScale
            shown: root.expanded
            onDismissed: root.expanded = false
            onVisibleChanged: if (!visible) root.panelLive = false
        }
    }
}
