import QtQuick
import "../../theme"

// Anillo de progreso circular (Canvas, sin depender de QtQuick.Shapes)
// para las metricas de Performance -- inspirado en los anillos de
// CPU/GPU/memoria del dashboard de caelestia-dots/shell.
Item {
    id: root

    property real uiScale: 1.0
    property real size: 100
    implicitWidth: size * uiScale
    implicitHeight: size * uiScale

    property real value: 0 // 0..1
    property color trackColor: Colors.track
    property string bigText: ""
    property string smallText: ""
    property real lineWidth: 7 * uiScale

    Canvas {
        id: canvas
        anchors.fill: parent

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();

            const cx = width / 2;
            const cy = height / 2;
            const r = Math.min(width, height) / 2 - root.lineWidth;
            const startAngle = -Math.PI / 2;
            const endAngle = startAngle + Math.PI * 2 * Math.max(0, Math.min(1, root.value));

            ctx.lineWidth = root.lineWidth;
            ctx.lineCap = "round";

            ctx.strokeStyle = root.trackColor;
            ctx.beginPath();
            ctx.arc(cx, cy, r, 0, Math.PI * 2);
            ctx.stroke();

            if (root.value > 0) {
                ctx.strokeStyle = Colors.accent;
                ctx.beginPath();
                ctx.arc(cx, cy, r, startAngle, endAngle);
                ctx.stroke();
            }
        }
    }

    // NO Behavior en `value` -- medido en vivo (`top` sobre el proceso de
    // quickshell mientras esta pestaña esta abierta): una animacion de
    // 400ms dispara `onValueChanged` -> `canvas.requestPaint()` en cada
    // frame de la transicion (~24 repintados de Canvas por anillo, x4
    // anillos, cada 2s), y eso solo ya causaba un pico de ~11-13% CPU
    // cada muestra -- el stutter reportado. Con el valor asignado directo
    // (un solo repintado por muestra) el mismo proceso se queda en 0-2%.
    onValueChanged: canvas.requestPaint()
    onTrackColorChanged: canvas.requestPaint()
    onLineWidthChanged: canvas.requestPaint()
    Component.onCompleted: canvas.requestPaint()

    Column {
        anchors.centerIn: parent
        spacing: 0

        UiText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.bigText
            font.pixelSize: 20 * root.uiScale
            font.weight: Font.DemiBold
        }

        UiText {
            visible: root.smallText !== ""
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.smallText
            opacity: 0.6
            font.pixelSize: 11 * root.uiScale
        }
    }
}
