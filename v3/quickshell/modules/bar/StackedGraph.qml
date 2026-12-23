import QtQuick

// Areas apiladas, mas nuevo a la derecha. history: [[v0, v1, ...], ...]
Canvas {
    id: root

    property var history: []
    property int historyLen: 45
    property var tints: []
    property real ceiling: 1
    // Alto minimo de cada franja en px, para que ninguna desaparezca.
    property real minBand: 0

    onHistoryChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        const h = root.history;
        const n = h.length;
        if (n < 2 || !(root.ceiling > 0))
            return;

        const step = root.width / Math.max(1, root.historyLen - 1);
        const x0 = root.width - (n - 1) * step;
        const px = h.map(p => p.map(v => v > 0 ? Math.max(root.minBand, v / root.ceiling * root.height) : 0));
        const tops = px.map(p => p.reduce((a, b) => a + b, 0));

        // Sin lugar para 1 px por franja, solo el total en un color.
        const flat = Math.max(...tops) < root.tints.length;

        // De la franja de arriba a la de abajo: cada una tapa lo que sobra de la anterior.
        for (let k = root.tints.length - 1; k >= 0; k--) {
            ctx.beginPath();
            for (let i = 0; i < n; i++)
                ctx.lineTo(x0 + i * step, Math.max(0, root.height - tops[i]));
            ctx.lineTo(root.width, root.height);
            ctx.lineTo(x0, root.height);
            ctx.closePath();
            ctx.fillStyle = root.tints[flat ? 0 : k];
            ctx.fill();
            if (flat)
                return;
            for (let i = 0; i < n; i++)
                tops[i] -= px[i][k];
        }
    }
}
