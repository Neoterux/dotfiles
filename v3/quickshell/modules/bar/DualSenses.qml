pragma Singleton
import QtQuick
import Quickshell.Io
import Quickshell.Services.UPower

// Mandos de hid-playstation. La bateria llega por UPower (sin polling); luz, LEDs y conexion, de sysfs.
QtObject {
    id: root

    readonly property var pads: UPower.devices.values.filter(d => d.nativePath.startsWith("ps-controller-battery-"))
    // nativePath -> { wireless, light, players }
    property var details: ({})

    readonly property string key: pads.map(d => d.nativePath).join()
    onKeyChanged: if (key) settle.restart()

    // Los LEDs se registran un instante despues que la bateria.
    readonly property Timer settle: Timer {
        interval: 1000
        onTriggered: root.refresh()
    }

    function refresh() {
        if (root.pads.length > 0)
            root.probe.running = true;
        if (root.pads.some(p => !root.editions[p.nativePath]))
            root.editionProbe.running = true;
    }

    readonly property Process probe: Process {
        // nombre|bus|rgb|brillo|leds. Solo builtins: un unico proceso.
        command: ["sh", "-c", "for b in /sys/class/power_supply/ps-controller-battery-*; do cd -P \"$b/device\" 2>/dev/null || continue; c=; v=; p=; for l in leds/*:rgb:indicator; do read -r c 2>/dev/null < \"$l/multi_intensity\"; read -r v 2>/dev/null < \"$l/brightness\"; done; for l in leds/*:white:player-*; do x=0; read -r x 2>/dev/null < \"$l/brightness\"; p=\"$p$x\"; done; echo \"${b##*/}|${PWD##*/}|$c|$v|$p\"; done"]
        stdout: StdioCollector {
            onStreamFinished: root.parse(text)
        }
    }

    function parse(text) {
        const out = {};
        for (const line of text.trim().split("\n")) {
            const [name, hid, rgb, brightness, leds] = line.split("|");
            if (!hid)
                continue;
            const c = (rgb || "").split(" ").map(Number);
            const max = Math.max(...c);
            out[name] = {
                wireless: hid.startsWith("0005:"),
                // A tope de brillo: el azul por defecto (0 0 128) casi no se ve en pantalla.
                light: c.length === 3 && max > 0 && brightness !== "0" ? Qt.rgba(c[0] / max, c[1] / max, c[2] / max, 1) : "#4b4659",
                players: [...(leds || "")].reduce((a, v, i) => v !== "0" ? a | (1 << i) : a, 0)
            };
        }
        root.details = out;
    }

    // nativePath -> codigo de edicion. El programa (scripts/build.sh) consulta cada mando una sola vez y lo recuerda.
    property var editions: ({})
    readonly property Process editionProbe: Process {
        command: [Qt.resolvedUrl("../../scripts/dualsense-edition").toString().replace("file://", "")]
        stdout: StdioCollector {
            onStreamFinished: {
                const out = {};
                for (const line of text.trim().split("\n")) {
                    const [name, code] = line.split("|");
                    if (code)
                        out[name] = code;
                }
                root.editions = out;
            }
        }
    }

    function edition(pad) {
        return DualSenseEditions.get(root.editions[pad.nativePath] || "");
    }

    function detail(pad) {
        return root.details[pad.nativePath] || { wireless: true, light: "#3d7bff", players: 0 };
    }

    function playerNumber(pad) {
        let n = 0;
        for (let m = root.detail(pad).players; m; m >>= 1)
            n += m & 1;
        return n;
    }

    function charging(pad) {
        return pad.state === UPowerDeviceState.Charging || pad.state === UPowerDeviceState.PendingCharge;
    }

    function stateText(pad) {
        if (pad.state === UPowerDeviceState.FullyCharged)
            return "Carga completa";
        if (root.charging(pad))
            return "Cargando";
        return pad.percentage <= 0.15 ? "Batería baja" : "En uso";
    }
}
