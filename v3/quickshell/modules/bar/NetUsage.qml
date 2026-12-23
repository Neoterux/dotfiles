pragma Singleton
import QtQuick
import Quickshell.Io

// Trafico de la interfaz de la ruta por defecto (NetRoute), en bytes/s y con
// historial; compartido por las barras de todos los monitores. Solo esa
// interfaz: sumar docker0/veth/br-* contaria dos veces el mismo paquete.
QtObject {
    id: root

    readonly property string iface: NetRoute.iface

    // bytes/s
    property real down: 0
    property real up: 0
    property var downHistory: []
    property var upHistory: []
    // Bytes desde que se levanto la interfaz (contadores del kernel).
    property real totalDown: 0
    property real totalUp: 0
    // 0 si el driver no la informa (wifi).
    property real linkMbps: 0
    // Full duplex: cada sentido tiene el enlace entero, manda el mas cargado.
    readonly property real linkUse: root.linkMbps > 0 ? Math.min(1, Math.max(root.down, root.up) * 8 / (root.linkMbps * 1e6)) : 0

    // Tope de los graficos: el pico de la ventana en escalones 1-2-5. Contra la
    // velocidad del enlace el trafico normal seria una linea plana.
    // El minimo evita que el ruido en reposo parezca actividad.
    readonly property real minCeiling: 100e3
    readonly property real ceiling: {
        const peak = Math.max(root.minCeiling, ...root.downHistory, ...root.upHistory);
        const p = Math.pow(10, Math.floor(Math.log10(peak)));
        return [1, 2, 5, 10].find(m => peak <= m * p * 1.0001) * p;
    }

    property real prevDown: -1
    property real prevUp: -1
    property real prevTime: 0

    onIfaceChanged: {
        root.prevDown = -1;
        root.down = 0;
        root.up = 0;
        root.linkMbps = 0;
        root.downHistory = [];
        root.upHistory = [];
    }

    readonly property FileView devFile: FileView {
        path: "/proc/net/dev"
        onLoaded: root.sample()
    }

    readonly property FileView speedFile: FileView {
        path: root.iface ? "/sys/class/net/" + root.iface + "/speed" : ""
        printErrors: false
        onLoaded: root.linkMbps = Math.max(0, parseInt(root.speedFile.text()) || 0)
        onLoadFailed: root.linkMbps = 0
    }

    readonly property Connections clock: Connections {
        target: SysUsage
        function onTicked(n) {
            root.devFile.reload();
            // El enlace casi nunca se renegocia: cada 16s alcanza.
            if (n % 8 === 0 && root.iface)
                root.speedFile.reload();
        }
    }

    function sample() {
        if (!root.iface)
            return;
        const t = root.devFile.text();
        const key = root.iface + ":";
        const line = t.split("\n").find(l => l.trim().startsWith(key));
        if (!line)
            return;
        const f = line.trim().substring(key.length).trim().split(/\s+/);
        const rx = +f[0];
        const tx = +f[8];
        const now = Date.now();
        // El tiempo real y no el intervalo del timer: tras suspender, o con la
        // barra trabada, el delta seria de otro largo.
        const secs = (now - root.prevTime) / 1000;
        // Contador menor que antes: la interfaz se recreo.
        if (root.prevDown >= 0 && secs > 0 && rx >= root.prevDown && tx >= root.prevUp) {
            root.down = (rx - root.prevDown) / secs;
            root.up = (tx - root.prevUp) / secs;
            root.downHistory = SysUsage.push(root.downHistory, root.down);
            root.upHistory = SysUsage.push(root.upHistory, root.up);
        }
        root.prevDown = rx;
        root.prevUp = tx;
        root.prevTime = now;
        root.totalDown = rx;
        root.totalUp = tx;
    }

    // Decimal (1 MB = 10^6), como la velocidad del enlace.
    function fmt(bytes, unit) {
        if (bytes >= 1e12)
            return (bytes / 1e12).toFixed(1) + " T" + unit;
        if (bytes >= 1e9)
            return (bytes / 1e9).toFixed(1) + " G" + unit;
        if (bytes >= 1e6)
            return (bytes / 1e6).toFixed(bytes < 1e7 ? 1 : 0) + " M" + unit;
        return Math.round(bytes / 1e3) + " K" + unit;
    }

    // Para la barra: hasta 4 caracteres ("340K", "1.2M").
    function fmtShort(bytes) {
        return root.fmt(bytes, "").replace(" ", "");
    }
}
