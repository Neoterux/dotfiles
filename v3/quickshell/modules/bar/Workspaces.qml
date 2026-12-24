import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Hyprland
import Quickshell.Io
import "../../theme"

// Equivalente a "hyprland/workspaces" de waybar, pero reactivo via la IPC
// nativa de Quickshell (Hyprland.workspaces) en vez de leer el socket a mano.
//
// Regla (pedido explicito): sin ventanas y sin foco, un punto; con ventanas, el
// icono de su app. El enfocado se estira y suma su numero.
Pill {
    id: root
    hPadding: 4 * uiScale

    // Barra duena de este pill: hace falta para saber que scratchpad esta
    // abierto en ESTE monitor (el pill de cada monitor resalta el suyo).
    property var panelWindow: null
    readonly property var monitor: root.panelWindow ? Hyprland.monitorFor(root.panelWindow.screen) : null

    backdrop: SlidingPill {
        id: highlight
        offset: root.contentX
        anchors.verticalCenter: parent.verticalCenter
        height: 24 * root.uiScale
        color: Colors.accent
        opacity: target && target.focused ? 1 : 0
        visible: opacity > 0

        Behavior on opacity { NumberAnimation { duration: 160 } }
    }

    // Los workspaces especiales (scratchpads) se llaman "special:<nombre>"
    // -- crudo, ese string no entra en un circulo de 20px y se desborda
    // pisando los pills vecinos. Se separan del v-for normal y se dibujan
    // aparte: "special:magic" (el de SUPER + P) siempre, y cualquier otro
    // mientras exista.
    readonly property var specials: {
        const names = ["special:magic"];
        for (const w of Hyprland.workspaces.values) {
            if (w.name.indexOf("special:") === 0 && names.indexOf(w.name) < 0)
                names.push(w.name);
        }
        return names;
    }

    // El scratchpad abierto en este monitor NO es su `activeWorkspace`: va
    // en un slot aparte (`specialWorkspace` del IPC crudo). Abrirlo o
    // cerrarlo solo emite `activespecial`; el unico listener de ese evento
    // vive en WorkspaceLayout.qml y re-lista los monitores de todas las barras.
    readonly property string shownSpecial: {
        const ipc = root.monitor ? root.monitor.lastIpcObject : null;
        const sp = ipc ? ipc.specialWorkspace : null;
        return sp && sp.name ? String(sp.name) : "";
    }

    // Con la config en Lua, `hyprctl dispatch` evalua su argumento como Lua
    // (ver la nota en hypr/hyprland-neo/workspaces/init.lua): el string
    // clasico "togglespecialworkspace magic" falla en silencio. Mismo
    // patron que PowerMenu.qml.
    Process {
        id: specialProc
    }

    function specialDispatch(lua: string) {
        if (specialProc.running)
            return;
        specialProc.command = ["hyprctl", "dispatch", lua];
        specialProc.running = true;
    }

    // Un circulo por scratchpad. Relleno de acento = abierto en este monitor;
    // apagado = vacio. Click izq muestra/oculta,
    // click der manda ahi la ventana activa. "magic" lleva su icono; los
    // demas, la inicial de su nombre.
    Repeater {
        model: root.specials

        delegate: Squircle {
            id: sp
            required property string modelData
            readonly property string shortName: sp.modelData.substring(8)
            readonly property bool exists: Hyprland.workspaces.values.some(w => w.name === sp.modelData)
            readonly property bool shown: root.shownSpecial === sp.modelData

            implicitWidth: 24 * root.uiScale
            implicitHeight: 24 * root.uiScale
            color: sp.shown ? Colors.accentSoft : (spArea.containsMouse ? Colors.surfaceHover : "transparent")

            UiIcon {
                anchors.centerIn: parent
                text: sp.shortName === "magic" ? "\u{f0068}" : sp.shortName.charAt(0).toUpperCase()
                color: sp.shown ? Colors.accent : Colors.fg
                opacity: sp.exists || sp.shown ? 1 : 0.35
                font.pixelSize: root.fontPixelSize
            }

            MouseArea {
                id: spArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: mouse => {
                    // Los nombres salen de Hyprland (sin comillas); igual se
                    // escapan porque entran en un string literal de Lua.
                    const name = sp.shortName.replace(/\\/g, "\\\\").replace(/"/g, "\\\"");
                    if (mouse.button === Qt.RightButton)
                        root.specialDispatch('hl.dsp.window.move({ workspace = "special:' + name + '" })');
                    else
                        root.specialDispatch('hl.dsp.workspace.toggle_special("' + name + '")');
                }
            }
        }
    }

    // El ObjectModel directo y no un `.filter()`: un array nuevo resetea el
    // Repeater y recrea todos los delegates con cada workspace que nace o muere.
    Repeater {
        model: Hyprland.workspaces

        delegate: Item {
            id: wsDelegate
            required property var modelData
            visible: wsDelegate.modelData.name.indexOf("special:") !== 0

            readonly property bool hasContent: wsDelegate.modelData.toplevels.values.length > 0
            // Preferir la ventana marcada "activated" dentro del
            // workspace (la que tendria foco si saltaras a el); si
            // ninguna, la primera de la lista.
            readonly property var focusedToplevel: {
                const wins = wsDelegate.modelData.toplevels.values;
                if (wins.length === 0)
                    return null;
                return wins.find(w => w.activated) || wins[0];
            }
            readonly property string appId: wsDelegate.focusedToplevel && wsDelegate.focusedToplevel.wayland ? wsDelegate.focusedToplevel.wayland.appId : ""
            // El appId de Wayland no siempre coincide con el nombre de
            // icono real (VSCode: appId "code-oss", icono
            // "com.visualstudio.code.oss") -- usar el appId directo como
            // nombre de icono resuelve "bien" (Quickshell.iconPath no
            // tira error) pero carga el placeholder "imagen rota" del
            // tema (cuadriculado magenta/negro) en vez de fallar, asi que
            // ni `status === Image.Ready` lo detecta. `hasThemeIcon`
            // confirma si el nombre existe de verdad ANTES de intentar
            // cargarlo, y DesktopEntries resuelve el nombre real del
            // .desktop cuando el appId no es directamente un icono.
            readonly property string resolvedIconName: {
                if (!wsDelegate.appId)
                    return "";
                // byId()/heuristicLookup() no avisan cuando termina el escaneo
                // de los .desktop, y la barra arranca antes: leer la lista
                // hace que el binding se recalcule al llenarse.
                DesktopEntries.applications.values;
                const entry = DesktopEntries.byId(wsDelegate.appId) || DesktopEntries.heuristicLookup(wsDelegate.appId);
                const name = entry ? entry.icon : wsDelegate.appId;
                return Quickshell.hasThemeIcon(name) ? name : "";
            }
            readonly property bool showDetail: wsDelegate.modelData.focused || wsDelegate.hasContent

            readonly property bool focused: wsDelegate.modelData.focused
            // Visible en otro monitor, sin el foco.
            readonly property bool shownElsewhere: wsDelegate.modelData.active && !wsDelegate.focused

            onFocusedChanged: if (focused) highlight.moveTo(wsDelegate)
            Component.onCompleted: if (focused) highlight.moveTo(wsDelegate)

            implicitWidth: (wsDelegate.focused ? (icon.visible ? 50 : 36) : wsDelegate.showDetail ? 28 : 18) * root.uiScale
            implicitHeight: 24 * root.uiScale

            Behavior on implicitWidth {
                Spring { duration: 420 }
            }

            Squircle {
                anchors.fill: parent
                visible: color.a > 0
                color: (wsArea.containsMouse && !wsDelegate.focused) || wsDelegate.shownElsewhere ? Colors.surfaceHover : "transparent"

                Behavior on color {
                    ColorAnimation { duration: 180 }
                }
            }

            // vacio y sin foco: solo un punto
            Rectangle {
                visible: !wsDelegate.showDetail
                anchors.centerIn: parent
                width: 6 * root.uiScale
                height: width
                radius: width / 2
                color: Colors.fg
                opacity: 0.35
            }

            Row {
                anchors.centerIn: parent
                scale: wsArea.pressed ? 0.85 : 1
                Behavior on scale { Spring { easing.bezierCurve: Motion.bouncy; duration: 380 } }
                spacing: 5 * root.uiScale

                IconImage {
                    id: icon
                    visible: wsDelegate.showDetail && wsDelegate.resolvedIconName !== "" && status === Image.Ready
                    anchors.verticalCenter: parent.verticalCenter
                    implicitSize: 16 * root.uiScale
                    source: wsDelegate.resolvedIconName ? Quickshell.iconPath(wsDelegate.resolvedIconName) : ""
                }

                UiText {
                    visible: wsDelegate.focused || (wsDelegate.showDetail && !icon.visible)
                    anchors.verticalCenter: parent.verticalCenter
                    text: wsDelegate.modelData.name
                    color: wsDelegate.focused ? Colors.textDark : Colors.fg
                    Behavior on color { ColorAnimation { duration: 160 } }
                    font.pixelSize: root.fontPixelSize
                    font.weight: wsDelegate.focused ? Font.Bold : Font.DemiBold
                }
            }

            MouseArea {
                id: wsArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: wsDelegate.modelData.activate()
            }
        }
    }
}
