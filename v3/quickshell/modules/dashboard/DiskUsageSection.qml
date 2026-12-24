import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import "../../theme"

// Particiones montadas: espacio libre en grande y barra de uso. Solo lee mientras existe.
ColumnLayout {
    id: root

    property real uiScale: 1.0
    property var disks: []

    spacing: 22 * root.uiScale

    function fmtSize(bytes) {
        const gib = bytes / (1024 * 1024 * 1024);
        if (gib >= 1024)
            return (gib / 1024).toFixed(1) + " TiB";
        return gib.toFixed(gib < 100 ? 1 : 0) + " GiB";
    }

    Process {
        id: dfProc
        running: true
        // Sin filesystems virtuales.
        command: ["df", "-B1", "-x", "tmpfs", "-x", "devtmpfs", "-x", "squashfs", "-x", "overlay", "-x", "proc", "-x", "sysfs", "-x", "cgroup2", "-x", "tracefs", "-x", "debugfs", "-x", "devpts", "-x", "mqueue", "-x", "efivarfs", "--output=source,fstype,size,used,avail,target"]
        stdout: StdioCollector {
            onStreamFinished: root.parse(text)
        }
    }

    Timer {
        interval: 30000
        running: true
        repeat: true
        onTriggered: dfProc.running = true
    }

    function parse(text) {
        const out = [];
        for (const line of text.trim().split("\n").slice(1)) {
            const [source, fstype, size, used, avail, ...target] = line.trim().split(/\s+/);
            if (target.length === 0)
                continue;
            const d = { source, fstype, size: Number(size), used: Number(used), avail: Number(avail), target: target.join(" ") };
            // Las chicas (/efi) solo cuando se estan llenando.
            if (d.size > 2 * 1024 ** 3 || d.used > d.size * 0.8)
                out.push(d);
        }
        root.disks = out;
    }

    Repeater {
        model: root.disks

        delegate: ColumnLayout {
            id: diskRow
            required property var modelData

            readonly property real usedFrac: diskRow.modelData.size > 0 ? diskRow.modelData.used / diskRow.modelData.size : 0
            readonly property bool full: diskRow.usedFrac > 0.9

            Layout.fillWidth: true
            spacing: 7 * root.uiScale

            RowLayout {
                Layout.fillWidth: true
                spacing: 8 * root.uiScale

                UiText {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    Layout.alignment: Qt.AlignBaseline
                    text: diskRow.modelData.target
                    font.pixelSize: 13 * root.uiScale
                    font.weight: Font.DemiBold
                    elide: Text.ElideMiddle
                }

                UiText {
                    Layout.alignment: Qt.AlignBaseline
                    text: root.fmtSize(diskRow.modelData.avail)
                    color: diskRow.full ? Colors.statusDown : Colors.fg
                    font.pixelSize: 19 * root.uiScale
                    font.weight: Font.DemiBold
                }

                UiText {
                    Layout.alignment: Qt.AlignBaseline
                    text: "libres"
                    color: Colors.fgMuted
                    font.pixelSize: 11 * root.uiScale
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 10 * root.uiScale
                radius: height / 2
                color: Colors.track

                Rectangle {
                    // Se llena al abrir.
                    property real shown: 0
                    Component.onCompleted: shown = Qt.binding(() => Math.min(1, diskRow.usedFrac))
                    width: Math.max(parent.height, parent.width * shown)
                    height: parent.height
                    radius: parent.radius
                    color: diskRow.full ? Colors.red : Colors.accent

                    Behavior on shown { Spring { easing.bezierCurve: Motion.smooth; duration: 700 } }
                }
            }

            RowLayout {
                Layout.fillWidth: true

                UiText {
                    Layout.fillWidth: true
                    text: Math.round(diskRow.usedFrac * 100) + "% · " + root.fmtSize(diskRow.modelData.used) + " de " + root.fmtSize(diskRow.modelData.size)
                    color: Colors.fgMuted
                    font.pixelSize: 11 * root.uiScale
                }

                UiText {
                    text: diskRow.modelData.source.replace("/dev/", "") + " · " + diskRow.modelData.fstype
                    color: Colors.fgMuted
                    opacity: 0.7
                    font.pixelSize: 10 * root.uiScale
                }
            }
        }
    }
}
