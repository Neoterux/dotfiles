import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import "../../theme"
import "../drawer"
import "../dashboard"

// Hora y fecha al centro, y el tema que esta sonando; al pasar el mouse abre el dashboard.
Pill {
    id: root
    interactive: true
    hoverable: true

    required property var panelWindow
    property bool expanded: false
    engaged: root.expanded

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
        enabled: true
    }

    function cap1(s) {
        return s.length > 0 ? s.charAt(0).toUpperCase() + s.slice(1) : s;
    }

    readonly property var player: Mpris.players.values.find(p => p.isPlaying && p.trackTitle) || null

    Item {
        id: song
        // Conserva el ultimo titulo mientras se achica.
        property string title: ""
        readonly property string current: root.player ? root.player.trackTitle : ""
        onCurrentChanged: if (current) title = current
        Component.onCompleted: title = current

        property real shown: root.player ? songRow.implicitWidth + 6 * root.uiScale : 0
        Behavior on shown { Spring { easing.bezierCurve: Motion.smooth; duration: 420 } }

        visible: shown > 0
        clip: true
        implicitWidth: shown
        implicitHeight: songRow.implicitHeight
        opacity: root.player ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 200 } }

        Row {
            id: songRow
            spacing: 6 * root.uiScale

            UiIcon {
                anchors.verticalCenter: parent.verticalCenter
                text: "\u{f0387}"
                color: Colors.accent
                font.pixelSize: root.iconPixelSize
            }

            UiText {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, 190 * root.uiScale)
                text: song.title
                elide: Text.ElideRight
                font.pixelSize: root.fontPixelSize
            }
        }
    }

    UiText {
        id: time
        property string next: Qt.formatTime(clock.date, "HH:mm")
        property real slide: 0
        onNextChanged: text ? roll.restart() : text = next
        Component.onCompleted: text = next
        opacity: 1 - Math.abs(slide)
        transform: Translate { y: time.slide * 9 * root.uiScale }

        SequentialAnimation {
            id: roll
            NumberAnimation { target: time; property: "slide"; to: -1; duration: 130; easing.type: Easing.InCubic }
            ScriptAction { script: { time.text = time.next; time.slide = 1; } }
            Spring { target: time; property: "slide"; to: 0; duration: 420 }
        }

        font.pixelSize: Math.round(14 * root.uiScale)
        font.weight: Font.DemiBold
    }

    UiText {
        text: root.cap1(clock.date.toLocaleDateString(Qt.locale("es_ES"), "ddd d MMM").replace(/\./g, ""))
        color: Colors.fgMuted
        font.pixelSize: root.fontPixelSize
    }

    // El puente hover->expanded (incluido el margen para cruzar del pill
    // al popup sin que se cierre) ya no vive aca: es `hoverOpen` en
    // Drawer.qml, que ahora usan todos los modulos con drawer.
    Drawer {
        id: dashPopup
        anchorItem: root
        panelWindow: root.panelWindow
        uiScale: root.uiScale
        shown: root.expanded
        hoverOpen: true
        hoverSource: root
        onOpenRequested: root.expanded = true
        onCloseRequested: root.expanded = false
        // ESC lo cierra sin tener que mover el mouse. No se vuelve a
        // abrir solo: el puente de hover dispara por CAMBIO de estado,
        // asi que hay que salir y volver a entrar.
        onEscapePressed: root.expanded = false

        // Medido: el Dashboard abierto cuesta ~12 MB y se devuelven al
        // destruirse (retainMs de Drawer, 20s despues de cerrar).
        Dashboard { uiScale: root.uiScale }
    }
}
