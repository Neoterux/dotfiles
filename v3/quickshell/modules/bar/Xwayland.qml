import QtQuick
import Quickshell.Io
import "../../theme"

// Estado de Xwayland: verde si corre y tiene su socket X, rojo si no.
// Hyprland no lo relanza si muere (2026-10-16: aborto al arrancar con
// /run/user lleno) y las apps X11 fallan sin decir por que -- vulkaninfo
// segfaulteaba y CoreCtrl no abria. Se pide el socket ademas del proceso
// porque un Xwayland colgado antes de crearlo tampoco sirve.
IconButton {
    id: root

    property bool up: true

    icon: "\u{f369}" // nf-linux-xorg
    iconColor: up ? Colors.statusUp : Colors.statusDown

    Process {
        id: probe
        command: ["sh", "-c", "pgrep -x Xwayland >/dev/null && [ -S \"/tmp/.X11-unix/X${DISPLAY#:}\" ]"]
        onExited: exitCode => root.up = exitCode === 0
    }

    // /tmp/.X11-unix no avisa por inotify a FileView y el proceso no tiene
    // servicio en Quickshell: polling barato.
    Timer {
        interval: 5000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            probe.running = false;
            probe.running = true;
        }
    }

    onLeftClicked: {
        probe.running = false;
        probe.running = true;
    }
}
