import QtQuick

// Curva suave + relleno degradado para una serie 0..1, mas nuevo a la derecha.
Canvas {
    id: root

    property var history: []
    property int historyLen: 45
    property color color: "#ebdbb2"
    property real lineWidth: 1.2
    property real fillAlpha: 0.38

    onHistoryChanged: requestPaint()
    onColorChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    function trace(ctx, w, h, lw) {
        const n = root.history.length;
        const step = w / Math.max(1, root.historyLen - 1);
        const x0 = w - (n - 1) * step;
        const y = i => lw / 2 + (1 - Math.max(0, Math.min(1, root.history[i]))) * (h - lw);
        ctx.beginPath();
        ctx.moveTo(x0, y(0));
        // Tangentes horizontales: suave sin pasarse nunca de los valores medidos.
        for (let i = 1; i < n; i++) {
            const x = x0 + i * step;
            ctx.bezierCurveTo(x - step / 2, y(i - 1), x - step / 2, y(i), x, y(i));
        }
        return x0;
    }

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        if (root.history.length < 2)
            return;

        const w = root.width;
        const h = root.height;
        const c = root.color;
        ctx.lineJoin = "round";
        ctx.lineCap = "round";

        if (root.fillAlpha > 0) {
            const x0 = root.trace(ctx, w, h, root.lineWidth);
            ctx.lineTo(w, h);
            ctx.lineTo(x0, h);
            ctx.closePath();
            ctx.fillStyle = Qt.rgba(c.r, c.g, c.b, root.fillAlpha);
            ctx.fill();
        }

        root.trace(ctx, w, h, root.lineWidth);
        ctx.lineWidth = root.lineWidth;
        ctx.strokeStyle = c;
        ctx.stroke();
    }
}
