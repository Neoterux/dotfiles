import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../../theme"

// Tarjeta flotante que cuelga de un item de la barra. El contenido va como
// hijo unico y solo existe mientras esta abierta (+ retainMs).
//
// No setear `shown: true` antes de que `anchorItem` este en una ventana:
// Quickshell crashea en QQuickItem::window().
PopupWindow {
    id: root

    required property Item anchorItem
    required property var panelWindow
    property real uiScale: 1.0
    // `visible` sobrevive a `shown` lo que dura la animacion de cierre.
    property bool shown: false
    // Opt-in: en los que abren por hover, el grab se comeria clicks ajenos.
    property bool dismissOnClickOutside: false

    // Abrir por hover: queda abierto con el mouse sobre `hoverSource` o la tarjeta.
    property bool hoverOpen: false
    property Item hoverSource: null
    property int hoverCloseDelay: 160
    // Traba mientras se arrastra un control de adentro (Slider.pressed).
    property bool hoverHold: false
    readonly property bool hovered: hoverTracker.containsMouse
    readonly property bool hoverWanted: root.hoverOpen && (root.hoverHold || (root.hoverSource && root.hoverSource.hovered) || root.hovered)

    signal openRequested
    signal closeRequested
    signal dismissed
    signal escapePressed

    // Pill no sigue el mouse si no se lo piden; IconButton no tiene `hoverable`.
    function armHoverSource() {
        if (root.hoverOpen && root.hoverSource && root.hoverSource.hoverable !== undefined)
            root.hoverSource.hoverable = true;
    }

    Component.onCompleted: root.armHoverSource()
    onHoverSourceChanged: root.armHoverSource()
    onHoverOpenChanged: root.armHoverSource()

    onHoverWantedChanged: {
        if (root.hoverWanted) {
            hoverCloseTimer.stop();
            root.openRequested();
        } else {
            hoverCloseTimer.restart();
        }
    }

    Timer {
        id: hoverCloseTimer
        interval: root.hoverCloseDelay
        onTriggered: root.closeRequested()
    }

    anchor.window: panelWindow
    anchor.item: anchorItem
    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom
    // Con el ajuste por defecto el popup colapsa contra la superficie de la barra.
    anchor.adjustment: PopupAdjustment.Slide

    readonly property real pad: 16 * uiScale
    // Aire a los costados: alinea la tarjeta con las islas y deja lugar al rebote.
    readonly property real side: 8 * uiScale
    // Del filo del ancla al de la isla, mas la separacion. Va adentro de la
    // superficie porque `anchor.margins` de PopupWindow no se aplica.
    readonly property real topGap: {
        if (!root.anchorItem || !root.panelWindow)
            return 0;
        const bottom = root.anchorItem.mapToItem(null, 0, root.anchorItem.height).y;
        return Math.max(0, Math.round(root.panelWindow.height - bottom)) + Math.round(8 * uiScale);
    }

    // 0 = cerrado, 1 = abierto.
    property real reveal: 0
    property real fade: 0

    readonly property real needW: body.width + pad * 2
    readonly property real needH: body.height + pad * 2
    // Abierta, la tarjeta cambia de tamaño animada; la superficie crece ya y se achica al final.
    property bool morph: false
    property real cardW: needW
    property real cardH: needH
    Behavior on cardW { enabled: root.morph; Spring { easing.bezierCurve: Motion.smooth; duration: 400 } }
    Behavior on cardH { enabled: root.morph; Spring { easing.bezierCurve: Motion.smooth; duration: 400 } }
    property real heldW: 0
    property real heldH: 0
    onNeedWChanged: root.hold()
    onNeedHChanged: root.hold()

    function hold() {
        root.heldW = Math.max(root.heldW, root.needW);
        root.heldH = Math.max(root.heldH, root.needH);
        settle.restart();
    }

    Timer {
        id: settle
        interval: 480
        onTriggered: {
            root.heldW = root.needW;
            root.heldH = root.needH;
        }
    }

    // El compositor centra el popup en el ancla y lo acota a la pantalla.
    property real anchorX: 0
    function placeX(w) {
        const max = root.panelWindow ? root.panelWindow.width - w : 0;
        return Math.max(0, Math.min(max, root.anchorX - w / 2));
    }

    implicitWidth: Math.max(heldW, needW) + side * 2
    implicitHeight: Math.max(heldH, needH) + topGap + side
    color: "transparent"
    visible: (shown || closeAnim.running) && body.item !== null

    // El contenido se construye al abrir y se destruye `retainMs` despues de cerrar.
    default property Component content
    property int retainMs: 20000

    Timer {
        id: retain
        interval: root.retainMs
    }

    // Unica forma de enterarse de un click afuera (`grabFocus` no renderiza). Con
    // hover se activa solo con el mouse adentro, para que ESC llegue.
    HyprlandFocusGrab {
        active: (root.dismissOnClickOutside && root.shown) || (root.hoverOpen && root.shown && root.hovered)
        windows: [root]
        onCleared: root.dismissed()
    }

    onShownChanged: {
        if (shown) {
            root.anchorX = root.anchorItem ? root.anchorItem.mapToItem(null, root.anchorItem.width / 2, 0).x : 0;
            retain.stop();
            closeAnim.stop();
            openAnim.restart();
            Qt.callLater(() => root.morph = root.shown);
        } else {
            root.morph = false;
            openAnim.stop();
            closeAnim.restart();
            if (root.retainMs > 0)
                retain.restart();
        }
    }

    ParallelAnimation {
        id: openAnim
        Spring { target: root; property: "reveal"; to: 1; duration: 480 }
        NumberAnimation { target: root; property: "fade"; to: 1; duration: 130; easing.type: Easing.OutCubic }
    }

    ParallelAnimation {
        id: closeAnim
        NumberAnimation { target: root; property: "reveal"; to: 0; duration: 170; easing.type: Easing.InOutCubic }
        NumberAnimation { target: root; property: "fade"; to: 0; duration: 150; easing.type: Easing.InOutQuad }
    }

    // Crece desde el boton que la abrio.
    Squircle {
        id: card
        x: root.side + root.placeX(root.cardW + root.side * 2) - root.placeX(root.width)
        y: root.topGap
        width: root.cardW
        height: root.cardH
        radius: 36 * root.uiScale
        color: Colors.glass
        strokeWidth: 0.5
        strokeColor: Colors.outline
        opacity: root.fade
        transform: Scale {
            origin.x: root.anchorX - root.placeX(root.width) - card.x
            xScale: 0.82 + 0.18 * root.reveal
            yScale: xScale
        }

        Item {
            id: inner
            anchors.fill: parent
            anchors.margins: root.pad
            clip: root.cardW !== root.needW || root.cardH !== root.needH
            focus: true
            Keys.onEscapePressed: event => {
                root.escapePressed();
                event.accepted = true;
            }

            Loader {
                id: body
                x: (inner.width - width) / 2
                active: root.shown || closeAnim.running || retain.running
                sourceComponent: root.content
            }
        }
    }

    // Encima de todo y sin botones: solo sigue el mouse, incluida la separacion con la barra.
    MouseArea {
        id: hoverTracker
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.NoButton
        propagateComposedEvents: true
    }
}
