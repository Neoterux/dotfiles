pragma Singleton
import QtQuick
import Quickshell.Io

// Ruta por defecto IPv4 (lo mismo que `ip route show default`), leida de
// /proc/net/route sin lanzar procesos; una sola para todas las barras.
QtObject {
    id: root

    property bool online: false
    property string iface: ""

    readonly property FileView file: FileView {
        path: "/proc/net/route"
        onLoaded: {
            const lines = root.file.text().split("\n");
            for (let i = 1; i < lines.length; i++) {
                const f = lines[i].split("\t");
                if (f[1] === "00000000" && f[7] === "00000000") {
                    root.iface = f[0];
                    root.online = true;
                    return;
                }
            }
            root.online = false;
            root.iface = "";
        }
    }

    readonly property Timer timer: Timer {
        interval: 10000
        running: true
        repeat: true
        onTriggered: root.file.reload()
    }
}
