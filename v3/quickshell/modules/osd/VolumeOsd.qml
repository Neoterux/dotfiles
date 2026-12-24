import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Pipewire
import Quickshell.Wayland
import "../../theme"

// Aviso de volumen al cambiarlo desde las teclas (o desde cualquier app).
Scope {
    id: root

    // Escala por nombre de monitor (shell.qml).
    required property var scaleFor
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property bool ready: !!sink && sink.ready && !!sink.audio
    readonly property bool muted: ready && sink.audio.muted
    readonly property real volume: ready ? sink.audio.volume : 0
    readonly property int pct: Math.round(volume * 100)

    // Salida + mudo + volumen: si solo cambio la salida, no hay nada que avisar.
    readonly property string sound: ready ? `${sink.id}|${muted}|${pct}` : ""
    property string last: ""
    property bool armed: false
    property bool shown: false
    // La ventana vive hasta que termina de irse.
    property bool live: false
    property var screen: null

    onSoundChanged: {
        const prev = root.last;
        root.last = root.sound;
        if (root.armed && prev && root.sound && prev.split("|")[0] === root.sound.split("|")[0] && OsdState.sliders === 0)
            root.flash();
    }

    function flash() {
        if (!root.shown) {
            const m = Hyprland.focusedMonitor;
            root.screen = Quickshell.screens.find(s => m && s.name === m.name) || Quickshell.screens[0];
        }
        root.live = true;
        root.shown = true;
        hide.restart();
    }

    PwObjectTracker {
        objects: root.sink ? [root.sink] : []
    }

    // Pipewire manda el volumen inicial un rato despues de arrancar.
    Timer {
        interval: 3000
        running: true
        onTriggered: root.armed = true
    }

    Timer {
        id: hide
        interval: 1300
        onTriggered: root.shown = false
    }

    LazyLoader {
        active: root.live

        PanelWindow {
            id: win
            readonly property real uiScale: root.screen ? root.scaleFor(root.screen.name) : 1
            property real reveal: 0
            onRevealChanged: if (reveal <= 0 && !root.shown) root.live = false

            screen: root.screen
            anchors.bottom: true
            margins.bottom: Math.round((root.screen ? root.screen.height : 1080) * 0.09)
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            implicitWidth: 300 * uiScale
            implicitHeight: 84 * uiScale
            color: "transparent"
            // Los clicks lo atraviesan.
            mask: Region {}

            Component.onCompleted: reveal = Qt.binding(() => root.shown ? 1 : 0)
            Behavior on reveal {
                Spring { duration: root.shown ? 440 : 200; easing.bezierCurve: root.shown ? Motion.spring : Motion.smooth }
            }

            Squircle {
                anchors.centerIn: parent
                width: 264 * win.uiScale
                height: 52 * win.uiScale
                color: Colors.glass
                strokeWidth: 0.5
                strokeColor: Colors.outline
                opacity: Math.min(1, win.reveal * 1.5)
                scale: 0.8 + 0.2 * win.reveal

                UiIcon {
                    id: glyph
                    x: 18 * win.uiScale
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.muted || root.pct === 0 ? "\u{f0581}" : root.pct < 34 ? "\u{f057f}" : root.pct < 67 ? "\u{f0580}" : "\u{f057e}"
                    color: root.muted ? Colors.fgMuted : Colors.fg
                    font.pixelSize: 21 * win.uiScale
                }

                Rectangle {
                    x: 52 * win.uiScale
                    anchors.verticalCenter: parent.verticalCenter
                    width: 150 * win.uiScale
                    height: 8 * win.uiScale
                    radius: height / 2
                    color: Colors.track

                    Rectangle {
                        // La escala llega a 150%, como el slider de la barra.
                        property real shown: Math.min(1, root.volume / 1.5)
                        Behavior on shown { Spring { easing.bezierCurve: Motion.smooth; duration: 220 } }
                        width: root.pct > 0 ? Math.max(height, parent.width * shown) : 0
                        height: parent.height
                        radius: height / 2
                        color: root.muted ? Colors.fgFaint : root.pct > 100 ? Colors.red : Colors.accent
                    }
                }

                UiText {
                    anchors.right: parent.right
                    anchors.rightMargin: 18 * win.uiScale
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.pct
                    color: root.muted ? Colors.fgMuted : Colors.fg
                    font.pixelSize: 14 * win.uiScale
                    font.weight: Font.DemiBold
                }
            }
        }
    }
}
