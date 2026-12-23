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

    // Lo que ocuparian los datos en uso sin comprimir: puede pasar de memTotalGiB.
    property real memUsedGiB: 0
    // Lo mismo que reportan free/htop: la swap en zram cuenta ya comprimida.
    property real memPhysicalGiB: 0
    // Datos guardados en la zram y RAM que ocupan; 0 sin zram.
    property real zramDataGiB: 0
    property real zramPoolGiB: 0
    property real memTotalGiB: 0
    // GiB: programas, kernel, GPU, resto sin desglosar; suman memUsedGiB
    property var memParts: [0, 0, 0, 0]
    property real memCacheGiB: 0
    property var memPartsHistory: []
    // Tope del grafico de RAM del drawer; el de la barra va de 0 a memTotalGiB.
    readonly property real memCeilingGiB: {
        const peak = Math.max(...root.memPartsHistory.map(p => p[0] + p[1] + p[2] + p[3]), 0) * 1.05;
        const step = peak <= 8 ? 1 : 4;
        const c = Math.max(2, Math.ceil(peak / step) * step);
        return Math.min(c, root.memTotalGiB || c);
    }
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

    // Bloqueante (es sysfs) para que caiga en la misma muestra que meminfo.
    readonly property FileView zramFile: FileView {
        path: "/sys/block/zram0/mm_stat"
        blockLoading: true
        printErrors: false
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
        return i < 0 ? NaN : parseInt(t.substring(i + key.length, t.indexOf("\n", i + key.length)));
    }

    function sampleMem() {
        const t = root.memFile.text();
        const total = root.field(t, "MemTotal:");
        if (!(total > 0))
            return;
        // MemAvailable: la cache de disco no cuenta como usada.
        const av = root.field(t, "MemAvailable:");
        // GPUReclaim: paginas libres que TTM guarda y devuelve bajo presion; MemAvailable no las suma.
        const gpuPool = root.field(t, "GPUReclaim:") || 0;
        const available = isNaN(av) ? total : Math.min(total, av + gpuPool);
        const physical = total - available;

        // mm_stat, en bytes: datos originales, comprimidos, RAM que ocupa el pool...
        root.zramFile.reload();
        const z = root.zramFile.text().trim().split(/\s+/);
        const zramData = (+z[0] || 0) / 1024;
        const zramPool = (+z[2] || 0) / 1024;
        const used = physical - zramPool + zramData;

        root.mem = Math.max(0, Math.min(1, used / total));
        root.memUsedGiB = used / 1048576;
        root.memPhysicalGiB = physical / 1048576;
        root.memTotalGiB = total / 1048576;
        root.zramDataGiB = zramData / 1048576;
        root.zramPoolGiB = zramPool / 1048576;

        const sum = keys => keys.reduce((a, k) => a + (root.field(t, "\n" + k + ":") || 0), 0);
        const programs = sum(["AnonPages", "Shmem"]) + zramData;
        // KernelStack no se suma: ya esta dentro de VmallocUsed.
        const kernel = sum(["SUnreclaim", "PageTables", "SecPageTables", "Percpu", "VmallocUsed"]);
        const gpu = sum(["GPUActive"]);
        const rest = Math.max(0, used - programs - kernel - gpu);
        root.memParts = [programs, kernel, gpu, rest].map(v => v / 1048576);
        root.memPartsHistory = root.push(root.memPartsHistory, root.memParts);
        root.memCacheGiB = Math.max(0, sum(["Cached", "Buffers", "SReclaimable", "GPUReclaim"]) - sum(["Shmem"])) / 1048576;

        const swapTotal = root.field(t, "SwapTotal:") || 0;
        const swapUsed = swapTotal - (root.field(t, "SwapFree:") || 0);
        root.swapTotalGiB = swapTotal / 1048576;
        root.swapUsedGiB = swapUsed / 1048576;
        root.swap = swapTotal > 0 ? swapUsed / swapTotal : 0;
    }
}
