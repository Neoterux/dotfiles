import Quickshell.Io

// Procesos: abre btop en una terminal.
IconButton {
    id: root
    icon: "\u{f0430}"

    Process {
        id: proc
        command: ["kitty", "--", "btop"]
    }

    onLeftClicked: proc.startDetached()
}
