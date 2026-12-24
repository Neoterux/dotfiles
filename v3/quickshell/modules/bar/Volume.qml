import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import Quickshell.Services.Pipewire
import "../../theme"
import "../drawer"
import "../osd"

// Equivalente a "wireplumber" de waybar, pero leyendo Pipewire directo
// (sin pasar por wpctl) para que el volumen se actualice reactivamente.
//
// Los iconos van como escapes unicode (\uXXXX / surrogate pairs), no como
// glifo pegado: pegar el caracter del Nerd Font directo termino guardando
// un string vacio para varios modulos.
Pill {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property bool muted: sink && sink.audio ? sink.audio.muted : false
    readonly property int volumePct: sink && sink.audio ? Math.round(sink.audio.volume * 100) : 0
    // Dispositivos de salida disponibles (parlantes, auriculares, HDMI,
    // etc.) -- isStream descarta los nodos de aplicaciones (esos son
    // "streams" que APUNTAN a un sink, no sinks en si).
    readonly property var audioSinks: Pipewire.nodes.values.filter(n => n.isSink && !n.isStream)

    required property var panelWindow
    property bool expanded: false
    engaged: root.expanded
    property bool sliderHeld: false
    onExpandedChanged: OsdState.sliders += expanded ? 1 : -1

    hPadding: 8 * uiScale
    interactive: true

    readonly property string glyph: root.muted || root.volumePct === 0 ? "\u{f0581}" : root.volumePct < 34 ? "\u{f057f}" : root.volumePct < 67 ? "\u{f0580}" : "\u{f057e}"

    // Mantiene el nodo "trackeado" para recibir sus cambios de volumen/mute.
    // name/description/isSink son constantes (no hace falta trackear los
    // demas sinks solo para listarlos en el selector).
    PwObjectTracker {
        objects: root.sink ? [root.sink] : []
    }

    UiIcon {
        text: root.glyph
        color: root.fg
        opacity: root.muted ? 0.4 : 1
        font.pixelSize: root.iconPixelSize
    }

    UiText {
        text: root.volumePct + "%"
        color: root.fg
        opacity: root.muted ? 0.4 : 1
        font.pixelSize: root.fontPixelSize
    }

    Process {
        id: mixer
        command: ["kitty", "--", "alsamixer", "-V", "all"]
    }

    onLeftClicked: root.expanded = !root.expanded
    onRightClicked: {
        if (root.sink && root.sink.audio)
            root.sink.audio.muted = !root.sink.audio.muted;
    }
    onWheelUp: {
        if (root.sink && root.sink.audio)
            root.sink.audio.volume = Math.min(1.5, root.sink.audio.volume + 0.05);
    }
    onWheelDown: {
        if (root.sink && root.sink.audio)
            root.sink.audio.volume = Math.max(0, root.sink.audio.volume - 0.05);
    }

    Drawer {
        id: volumeDrawer
        anchorItem: root
        panelWindow: root.panelWindow
        uiScale: root.uiScale
        shown: root.expanded
        // Se abre al pasar el mouse, igual que los applets de la derecha:
        // el puente hover->expanded vive en Drawer.qml (ver `hoverOpen`).
        hoverOpen: true
        hoverSource: root
        // Mientras se arrastra el slider, el mouse puede salirse del
        // popup sin soltar (el MouseArea del slider se queda con el grab)
        // y el hover cerraria el drawer a mitad de la arrastrada.
        hoverHold: root.sliderHeld
        onOpenRequested: root.expanded = true
        onCloseRequested: root.expanded = false
        // ESC lo cierra sin mover el mouse. No se reabre solo: el puente
        // de hover dispara por CAMBIO de estado, hay que salir y volver.
        onEscapePressed: root.expanded = false

        ColumnLayout {
            spacing: 12 * root.uiScale

            RowLayout {
                Layout.fillWidth: true
                spacing: 10 * root.uiScale

                UiText {
                    text: "Volumen"
                    font.weight: Font.DemiBold
                    font.pixelSize: 13 * root.uiScale
                    elide: Text.ElideRight
                    Layout.preferredWidth: 180 * root.uiScale
                }

                UiText {
                    text: root.volumePct + "%"
                    font.pixelSize: 13 * root.uiScale
                    font.weight: Font.DemiBold
                }
            }

            RowLayout {
                spacing: 10 * root.uiScale

                UiIcon {
                    text: root.glyph
                    font.pixelSize: 19 * root.uiScale

                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -4
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (root.sink && root.sink.audio)
                                root.sink.audio.muted = !root.sink.audio.muted;
                        }
                    }
                }

                Slider {
                    Layout.fillWidth: true
                    uiScale: root.uiScale
                    // Rojo por encima del 100%: ahi ya distorsiona.
                    fillColor: value * 1.5 > 1.005 ? Colors.red : Colors.accent
                    onPressedChanged: root.sliderHeld = pressed
                    Component.onDestruction: root.sliderHeld = false
                    value: root.sink && root.sink.audio ? root.sink.audio.volume / 1.5 : 0
                    onMoved: v => {
                        if (root.sink && root.sink.audio)
                            root.sink.audio.volume = v * 1.5;
                    }
                }
            }


            UiText {
                text: "Salida"
                opacity: 0.5
                font.pixelSize: 11 * root.uiScale
                font.weight: Font.DemiBold
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4 * root.uiScale

                Repeater {
                    model: root.audioSinks

                    delegate: Item {
                        id: sinkDelegate
                        required property var modelData
                        readonly property bool isDefault: root.sink && sinkDelegate.modelData.id === root.sink.id

                        Layout.fillWidth: true
                        implicitHeight: sinkRow.implicitHeight + 8 * root.uiScale

                        Squircle {
                            anchors.fill: parent
                            radius: 15 * root.uiScale
                            color: sinkDelegate.isDefault ? Colors.surface : (sinkArea.containsMouse ? Colors.surfaceHover : "transparent")

                            Behavior on color {
                                ColorAnimation { duration: 100 }
                            }
                        }

                        RowLayout {
                            id: sinkRow
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.margins: 6 * root.uiScale
                            spacing: 8 * root.uiScale

                            UiIcon {
                                text: sinkDelegate.isDefault ? "\u{f012c}" : ""
                                color: Colors.accent
                                font.pixelSize: 11 * root.uiScale
                                Layout.preferredWidth: 12 * root.uiScale
                            }

                            UiText {
                                Layout.fillWidth: true
                                text: sinkDelegate.modelData.description || sinkDelegate.modelData.name
                                opacity: sinkDelegate.isDefault ? 1 : 0.75
                                font.pixelSize: 12 * root.uiScale
                                font.weight: sinkDelegate.isDefault ? Font.DemiBold : Font.Normal
                                elide: Text.ElideRight
                            }
                        }

                        MouseArea {
                            id: sinkArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Pipewire.preferredDefaultAudioSink = sinkDelegate.modelData
                        }
                    }
                }

                UiText {
                    visible: root.audioSinks.length === 0
                    text: "Sin salidas detectadas"
                    opacity: 0.5
                    font.pixelSize: 11 * root.uiScale
                }
            }

            ActionChip {
                uiScale: root.uiScale
                text: "Mezclador"
                tint: Colors.fg
                variant: "outline"
                onClicked: {
                    root.expanded = false;
                    mixer.startDetached();
                }
            }
        }
    }
}
