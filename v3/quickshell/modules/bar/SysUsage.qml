pragma Singleton
import QtQuick
import Quickshell.Io

// Uso de CPU/RAM y su historial, compartido por las barras de todos los monitores.
QtObject {
    id: root

    readonly property int interval: 2000
    readonly property int historyLen: 45

    // 0..1
    property real cpu: 0
    property real mem: 0
    property real swap: 0
    property var cpuHistory: []
    property var memHistory: []

    property real memUsedGiB: 0
    property real memTotalGiB: 0
    property real swapUsedGiB: 0
    property real swapTotalGiB: 0

    property real prevTotal: -1
    property real prevIdle: -1
    property int ticks: 0

    // Reloj compartido: TempSensors lee en el mismo tick para que todo caiga en un solo frame.
    signal ticked(int n)

    readonly property FileView statFile: FileView {
        path: "/proc/stat"
        onLoaded: root.sampleCpu()
    }

    readonly property FileView memFile: FileView {
        path: "/proc/meminfo"
        onLoaded: root.sampleMem()
    }

    readonly property Timer timer: Timer {
        interval: root.interval
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            root.statFile.reload();
            root.memFile.reload();
            root.ticked(root.ticks++);
        }
    }

    function push(history, v) {
        const h = history.length < root.historyLen ? history.slice() : history.slice(1);
        h.push(v);
        return h;
    }

    function sampleCpu() {
        const t = root.statFile.text();
        const f = t.substring(5, t.indexOf("\n")).trim().split(" ");
        let total = 0;
        for (let i = 0; i < f.length; i++)
            total += +f[i];
        const idle = +f[3] + (+f[4] || 0);

        if (root.prevTotal >= 0) {
            const totalDelta = total - root.prevTotal;
            if (totalDelta > 0) {
                root.cpu = Math.max(0, Math.min(1, 1 - (idle - root.prevIdle) / totalDelta));
                root.cpuHistory = root.push(root.cpuHistory, root.cpu);
            }
        }
        root.prevTotal = total;
        root.prevIdle = idle;
    }

    function field(t, key) {
        const i = t.indexOf(key);
        return i < 0 ? NaN : parseInt(t.substring(i + key.length, t.indexOf("\n", i)));
    }

    function sampleMem() {
        const t = root.memFile.text();
        const total = root.field(t, "MemTotal:");
        if (!(total > 0))
            return;
        // MemAvailable: la cache de disco no cuenta como usada.
        const av = root.field(t, "MemAvailable:");
        const available = isNaN(av) ? total : av;
        root.mem = Math.max(0, Math.min(1, 1 - available / total));
        root.memHistory = root.push(root.memHistory, root.mem);
        root.memUsedGiB = (total - available) / 1048576;
        root.memTotalGiB = total / 1048576;

        const swapTotal = root.field(t, "SwapTotal:") || 0;
        const swapUsed = swapTotal - (root.field(t, "SwapFree:") || 0);
        root.swapTotalGiB = swapTotal / 1048576;
        root.swapUsedGiB = swapUsed / 1048576;
        root.swap = swapTotal > 0 ? swapUsed / swapTotal : 0;
    }
}
