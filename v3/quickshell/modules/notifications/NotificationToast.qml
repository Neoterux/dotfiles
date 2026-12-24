import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Notifications
import "../../theme"
import "../bar"

// Una tarjeta de notificacion "toast" -- usada tanto por el popup
// (NotificationPopupWindow.qml, se autodestruye por su timer) como por
// el historial (NotificationCenter.qml, se queda hasta que la
// descartes). `dismissable` distingue el boton de cierre en cada caso:
// en el popup solo saca el toast de pantalla (sigue en el historial); en
// el historial, cierra la notificacion de verdad (avisa al que la mando).
Squircle {
    id: root

    property real uiScale: 1.0
    required property var notification
    property bool isPopupContext: true

    // `notification` puede ser null y no es un caso raro: el toast la
    // busca por id (findTracked) y el objeto se destruye antes de que su
    // id salga de `popupIds`. Sin guardas, cada destruccion deja una
    // andanada de "TypeError: Cannot read property of null" en el log --
    // y en un borrado masivo eso es escribir al log dentro del bucle
    // caliente. `visible: !!notification` ya evitaba VERLA rota, pero no
    // evitaba EVALUAR los bindings.
    readonly property bool valid: !!notification

    readonly property color urgencyColor: !root.valid ? Colors.accent : (notification.urgency === NotificationUrgency.Critical ? Colors.network : (notification.urgency === NotificationUrgency.Low ? Colors.fg : Colors.accent))

    // Icono: mismo criterio que el resto del repo (ver CLAUDE.md) --
    // `hasThemeIcon` ANTES de armar el source, `notification.image` (si
    // vino) tiene prioridad sobre el nombre de icono de la app.
    readonly property string resolvedIconSource: {
        if (!root.valid)
            return "";
        if (notification.image)
            return notification.image;
        const n = notification.appIcon;
        return n && Quickshell.hasThemeIcon(n) ? Quickshell.iconPath(n) : "";
    }

    // La accion con id "default" es especial (spec de freedesktop): se
    // dispara al clickear la notificacion ENTERA, no un boton -- los
    // daemons que se portan bien (dunst, mako) no la muestran como chip
    // aparte. Sin este filtro, Claude Code (entre otras apps) manda esa
    // accion con texto vacio/no pensado para mostrarse, y se ve como un
    // chip vacio sin texto -- confirmado en vivo con la notificacion real
    // "Claude is waiting for your input".
    readonly property var visibleActions: !root.valid ? [] : notification.actions.filter(a => a.identifier !== "default" && a.text !== "")

    signal closeRequested

    // Entrada: 0 = afuera de la pantalla, 1 = en su lugar. Solo los toasts; en el historial estan quietos.
    property real enter: root.isPopupContext ? 0 : 1
    property real exitDistance: width + 24 * uiScale
    transform: Translate { x: (1 - root.enter) * root.exitDistance }
    opacity: Math.min(1, root.enter * 1.6)

    // Lo prende el que maneja la lista de toasts cuando a este le toca
    // irse (se le vencio el timeout, o le tocaron la X). No lo destruye:
    // le avisa que se queme, y recien cuando termina emite `exited`
    // para que lo saquen del modelo.
    property bool exiting: false
    signal exited

    Spring {
        target: root
        property: "enter"
        from: 0
        to: 1
        duration: 560
        running: root.isPopupContext && !root.exiting
    }

    // Al irse se quema en pixeles (shaders/burn.frag): 0 = entera, 1 = ceniza.
    property real burn: 0
    NumberAnimation {
        target: root
        property: "burn"
        to: 1
        duration: 750
        running: root.exiting
        onFinished: root.exited()
    }

    // La capa y el shader solo existen mientras se quema.
    layer.enabled: root.burn > 0
    layer.effect: ShaderEffect {
        // Declarada a mano: si no, layer.effect no la encuentra y sale en negro.
        property var source
        property real progress: root.burn
        property real cell: Math.max(2, Math.round(3 * root.uiScale))
        readonly property real seed: Math.random() * 100
        readonly property vector2d size: Qt.vector2d(width, height)
        property color hot: Colors.yellow
        property color ember: Colors.red
        fragmentShader: Qt.resolvedUrl("../../shaders/burn.frag.qsb")
    }

    implicitWidth: 340 * uiScale
    implicitHeight: content.implicitHeight + 20 * uiScale
    radius: 22 * uiScale
    color: root.isPopupContext ? Colors.glass : Colors.surface
    strokeWidth: !root.isPopupContext ? 0 : root.valid && root.notification.urgency === NotificationUrgency.Critical ? 1 : 0.5
    strokeColor: root.valid && root.notification.urgency === NotificationUrgency.Critical ? Colors.network : Colors.outline

    // Click del medio en cualquier parte de la tarjeta = descartarla, lo
    // mismo que la X (convencion de dunst/mako/swaync). Va declarado ANTES
    // del contenido a proposito: el hit-test de QtQuick va del ultimo hijo
    // al primero, asi que esto queda por DEBAJO de la X y de los chips de
    // accion. Y como solo acepta el boton del medio, los clicks izquierdos
    // pasan de largo -- ni les roba los suyos a los chips, ni le corta el
    // arrastre al Flickable del historial.
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.MiddleButton
        onClicked: root.closeRequested()
    }

    ColumnLayout {
        id: content
        anchors.fill: parent
        anchors.margins: 12 * root.uiScale
        spacing: 6 * root.uiScale

        RowLayout {
            Layout.fillWidth: true
            spacing: 10 * root.uiScale

            Squircle {
                Layout.preferredWidth: 36 * root.uiScale
                Layout.preferredHeight: 36 * root.uiScale
                color: Qt.rgba(root.urgencyColor.r, root.urgencyColor.g, root.urgencyColor.b, 0.18)

                IconImage {
                    id: appIcon
                    anchors.centerIn: parent
                    implicitSize: 22 * root.uiScale
                    source: root.resolvedIconSource
                    visible: source !== "" && status === Image.Ready
                }

                UiIcon {
                    visible: !appIcon.visible
                    anchors.centerIn: parent
                    text: "\u{f009c}"
                    color: root.urgencyColor
                    font.pixelSize: 19 * root.uiScale
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1 * root.uiScale

                UiText {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    text: root.valid ? root.notification.summary : ""
                    font.pixelSize: 13 * root.uiScale
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                }

                UiText {
                    visible: root.valid && root.notification.appName !== ""
                    text: root.valid ? root.notification.appName : ""
                    opacity: 0.5
                    font.pixelSize: 10 * root.uiScale
                }
            }

            UiIcon {
                text: "\u{f0156}"
                opacity: 0.5
                font.pixelSize: 16 * root.uiScale

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -6
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.closeRequested()
                }
            }
        }

        UiText {
            visible: root.valid && root.notification.body !== ""
            Layout.fillWidth: true
            text: root.valid ? root.notification.body : ""
            textFormat: Text.StyledText
            opacity: 0.8
            font.pixelSize: 11 * root.uiScale
            wrapMode: Text.WordWrap
            maximumLineCount: 4
            elide: Text.ElideRight
        }

        RowLayout {
            visible: root.visibleActions.length > 0
            Layout.fillWidth: true
            spacing: 8 * root.uiScale

            Repeater {
                model: root.visibleActions

                delegate: ActionChip {
                    required property var modelData
                    uiScale: root.uiScale
                    text: modelData.text
                    variant: "outline"
                    tint: root.urgencyColor
                    onClicked: modelData.invoke()
                }
            }
        }
    }
}
