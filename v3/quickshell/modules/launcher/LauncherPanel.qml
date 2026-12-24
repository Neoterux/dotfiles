import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../../theme"

// Ventana del launcher: al centro, en el tercio de arriba. Es un PanelWindow
// porque el buscador necesita teclado y un PopupWindow con `grabFocus` no se dibuja.
PanelWindow {
    id: root

    property bool shown: false
    property real uiScale: 1.0
    required property var panelScreen
    // La barra: clickearla no cuenta como afuera (el boton ya cierra solo).
    required property var barWindow
    property alias content: launcherContent

    screen: panelScreen
    visible: shown || closeAnim.running
    focusable: shown

    // Sin `left`/`right` el compositor lo centra.
    anchors.top: true
    margins.top: Math.round(panelScreen.height * 0.16)

    // Lugar para el rebote, y alto fijo: Hyprland anima cada cambio de tamaño.
    readonly property real side: 16 * uiScale
    implicitWidth: 620 * uiScale + side * 2
    implicitHeight: launcherContent.fullHeight + side * 2
    color: "transparent"
    exclusiveZone: 0
    mask: Region { item: card }

    signal dismissed

    HyprlandFocusGrab {
        active: root.shown
        windows: [root, root.barWindow]
        onCleared: root.dismissed()
    }

    Squircle {
        id: card
        x: root.side
        y: root.side
        width: parent.width - root.side * 2
        height: launcherContent.implicitHeight
        radius: 34 * root.uiScale
        color: Colors.glass
        strokeWidth: 0.5
        strokeColor: Colors.outline
        opacity: 0
        scale: 0.9
        clip: heightAnim.running

        Behavior on height {
            enabled: root.shown && !openAnim.running
            Spring { id: heightAnim; easing.bezierCurve: Motion.smooth; duration: 320 }
        }

        AppLauncher {
            id: launcherContent
            uiScale: root.uiScale
            width: parent.width
            onCloseRequested: root.dismissed()
        }

        ParallelAnimation {
            id: openAnim
            NumberAnimation { target: card; property: "opacity"; to: 1; duration: 130; easing.type: Easing.OutCubic }
            Spring { target: card; property: "scale"; to: 1; duration: 460 }
        }

        ParallelAnimation {
            id: closeAnim
            NumberAnimation { target: card; property: "opacity"; to: 0; duration: 130; easing.type: Easing.InQuad }
            NumberAnimation { target: card; property: "scale"; to: 0.94; duration: 140; easing.type: Easing.InCubic }
        }
    }

    // Launcher.qml lo crea ya con `shown` en true (LazyLoader).
    Component.onCompleted: if (shown) {
        openAnim.restart();
        launcherContent.focusSearch();
    }

    onShownChanged: {
        if (shown) {
            closeAnim.stop();
            openAnim.restart();
            launcherContent.focusSearch();
        } else {
            openAnim.stop();
            closeAnim.restart();
        }
    }
}
