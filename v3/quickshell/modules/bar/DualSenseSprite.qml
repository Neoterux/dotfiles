import QtQuick
import "../../theme"

// DualSense en pixel art. Cada letra es un pixel; su color sale de `edition` (ver DualSenseEditions).
Canvas {
    id: root

    property bool compact: false
    property int px: 1
    property real level: 0
    property bool charging: false
    property color light: "#3d7bff"
    // LEDs de jugador prendidos, bit 0 = el de la izquierda
    property int players: 0
    // Parpadeo del segmento que se esta cargando
    property bool blink: false

    readonly property var rows: compact ? small : big
    readonly property int percent: Math.round(level * 100)
    readonly property color levelColor: percent <= 15 ? Colors.statusDown : percent <= 35 ? "#d79921" : "#79a11f"

    implicitWidth: rows[0].length * px
    implicitHeight: rows.length * px

    onRowsChanged: requestPaint()
    onPxChanged: requestPaint()
    onLevelChanged: requestPaint()
    onChargingChanged: requestPaint()
    onLightChanged: requestPaint()
    onPlayersChanged: requestPaint()
    onBlinkChanged: requestPaint()

    property var edition: DualSenseEditions.get("")
    onEditionChanged: requestPaint()

    // Colores que no cambian con la edicion
    readonly property var fixed: ({ D: "#17141f", m: "#7c746e" })
    readonly property string playerKeys: "abhfe"

    readonly property var small: [
        "...ggg........ggg...",
        "..WWWLTTTTTTTTLWWW..",
        ".WWWWLTTTTTTTTLWWWW.",
        ".WCWWLTTTTTTTTLWW1W.",
        "WCCCWWLTTTTTTLWW4W2W",
        "WWCWWKKKKKKKKKKWW3WW",
        "WWWWKRRKKPPKKRRKWWWW",
        "WWWWKRRKKPPKKRRKWWWW",
        "WWWWWKKKKKKKKKKWWWWW",
        "WWWWS..........SWWWW",
        "WWWS............SWWW",
        ".SS..............SS."
    ]
    readonly property var big: [
        "........gggggg........................gggggg........",
        "......gGGGGGGG........................GGGGGGGg......",
        "........WWWWWWWWTtTTTTTTTTTTTTTTTTtTWWWWWWWW........",
        "......WWWWWWWWWWLTTTTTTTTTTTTTTTTTTLWWWWWWWWWW......",
        ".....WWWWWWWWWWWLTTTTTTTTTTTTTTTTTTLWWWWWWWWWWW.....",
        ".....WWWWWWWWOWWLTTTTTTTTTTTTTTTTTTLWWOWWWWWWWW.....",
        "....WWWWWWWWWOWWLTTTTTTTTTTTTTTTTTTLWWOWWWWWWWWW....",
        "....WWWWWWWWWOWWWLTTTTTTTTTTTTTTTTLWWWOWWWWWWWWW....",
        "...WWWWWccWWWWWWWLTTTTTTTTTTTTTTTTLWWWWWW11WWWWWW...",
        "...WWWWWCCWWWWWWWLTTTTTTTTTTTTTTTTLWWWWWW11WWWWWW...",
        "...WWWcCWWCcWWWWWLTTTTTTTTTTTTTTTTLWWWW44WW22WWWW...",
        "...WWWcCWWCcWWWWWWLTTTTTTTTTTTTTTLWWWWW44WW22WWWW...",
        "..WWWWWWCCWWWWWWWWLttttttttttttttLWWWWWWW33WWWWWWW..",
        "..SWWWWWccWWWWWKKKKKaKKbKhhKfKKeKKKKKWWWW33WWWWWWS..",
        "..SWWWWWWWWWWKKKRRRRKKKKKKKKKKKKRRRRKKKWWWWWWWWWWS..",
        "..SWWWWWWWWWKKKRDDDDRKKDKDDKDKKRDDDDRKKKWWWWWWWWWS..",
        ".SWWWWWWWWWWKKRDddddDRKKKKKKKKRDddddDRKKWWWWWWWWWWS.",
        ".SWWWWWWWWWWKKRDddddDRKKKPPKKKRDddddDRKKWWWWWWWWWWS.",
        ".SWWWWWWWWWWKKRDddddDRKKPPPPKKRDddddDRKKWWWWWWWWWWS.",
        ".SWWWWWWWWWWKKKRDDDDRKKKKPPKKKKRDDDDRKKKWWWWWWWWWWS.",
        ".SWWWWWWWWWWKKKKRRRRKKKKKKKKKKKKRRRRKKKKWWWWWWWWWWS.",
        ".SWWWWWWWWWWKKKKKKKKKKKKmmmmKKKKKKKKKKKKWWWWWWWWWWS.",
        ".SWWWWWWWWWWKKKKKKK..............KKKKKKKWWWWWWWWWWS.",
        "SWWWWWWWWWKKKK........................KKKKWWWWWWWWWS",
        "SWWWWWWWWKKK............................KKKWWWWWWWWS",
        "SWWWWWWWWKKK............................KKKWWWWWWWWS",
        "SWWWWWWWKKK..............................KKKWWWWWWWS",
        ".SWWWWWWKK................................KKWWWWWWS.",
        ".SWWWWWWKK................................KKWWWWWWS.",
        ".SWWWWWWK..................................KWWWWWWS.",
        ".SWWWWWKK..................................KKWWWWWS.",
        "..SsWWsK....................................KsWWsS..",
        "..SSssSS....................................SSssSS..",
        "....SS........................................SS...."
    ]

    // Tipografia de 3x5, una fila por numero (3 bits)
    readonly property var font: ({
            0: [7, 5, 5, 5, 7], 1: [2, 6, 2, 2, 7], 2: [7, 1, 7, 4, 7], 3: [7, 1, 3, 1, 7], 4: [5, 5, 7, 1, 1],
            5: [7, 4, 7, 1, 7], 6: [7, 4, 7, 5, 7], 7: [7, 1, 2, 2, 2], 8: [7, 5, 7, 5, 7], 9: [7, 5, 7, 1, 7]
        })

    // Franja del tatuaje de Kratos: de la derecha del touchpad a la punta de la empuñadura
    function onStripe(x, y) {
        const k = root.compact ? root.big[0].length / root.small[0].length : 1;
        const bx = x * k, by = y * k;
        return bx > 30 && bx <= (by <= 21 ? 43 + (by - 2) * 0.42 : 51 - (by - 21) * 0.75);
    }

    function colorOf(c, x, y) {
        const e = root.edition;
        if (c === "L")
            return root.light;
        const led = root.playerKeys.indexOf(c);
        if (led >= 0)
            return root.players & (1 << led) ? "#ffffff" : root.fixed.D;
        if (e.stripe && "WsSGgO".includes(c) && root.onStripe(x, y))
            return e.stripe["sSgO".includes(c) ? 1 : 0];
        if (c === "K" && e.center) {
            const first = root.compact ? 5 : 13;
            const step = root.compact ? 2 : 1;
            return e.center[Math.min(e.center.length - 1, (y - first) * step)];
        }
        return root.fixed[c] || e[c];
    }

    function drawEmblem(ctx) {
        const p = root.px;
        const rows = root.edition.emblem;
        const x0 = Math.round((root.big[0].length - rows[0].length) / 2);
        const y0 = 9 - rows.length + (rows.length < 7 ? 0 : 1);
        ctx.fillStyle = root.edition.V;
        rows.forEach((row, y) => {
            for (let x = 0; x < row.length; x++) {
                if (row[x] !== ".")
                    ctx.fillRect((x0 + x) * p, (y0 + y) * p, p, p);
            }
        });
    }

    function drawDigits(ctx) {
        const p = root.px;
        const digits = String(root.percent);
        let x = root.big[0].length / 2 - Math.floor((digits.length * 4 - 1) / 2) - (digits.length % 2 ? 1 : 0);
        ctx.fillStyle = root.edition.V;
        for (const c of digits) {
            root.font[c].forEach((bits, y) => {
                for (let i = 0; i < 3; i++) {
                    if (bits & (4 >> i))
                        ctx.fillRect((x + i) * p, (3 + y) * p, p, p);
                }
            });
            x += 4;
        }
    }

    // Barra de 12 pixeles al pie del touchpad
    function drawLevel(ctx) {
        const p = root.px;
        const x0 = root.big[0].length / 2 - 6;
        const lit = Math.max(1, Math.round(root.level * 12));
        for (let i = 0; i < 12; i++) {
            const on = i < lit && !(root.blink && i === lit - 1);
            ctx.fillStyle = on ? root.levelColor : root.edition.t;
            ctx.fillRect((x0 + i) * p, 10 * p, p, 2 * p);
        }
    }

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        const p = root.px;
        root.rows.forEach((row, y) => {
            for (let x = 0; x < row.length; ) {
                const c = row[x];
                const color = c === "." ? "" : root.colorOf(c, x, y);
                let end = x + 1;
                while (row[end] === c && (c === "." || root.colorOf(c, end, y) === color))
                    end++;
                if (color) {
                    ctx.fillStyle = color;
                    ctx.fillRect(x * p, y * p, (end - x) * p, p);
                }
                x = end;
            }
        });
        if (root.compact)
            return;
        if (root.edition.emblem)
            root.drawEmblem(ctx);
        else
            root.drawDigits(ctx);
        root.drawLevel(ctx);
    }
}
