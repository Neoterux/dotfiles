import Quickshell.Io

// Abre una terminal (kitty).
IconButton {
    id: root
    icon: "\u{f07b7}"

    Process {
        id: proc
        command: ["kitty"]
    }

    onLeftClicked: proc.startDetached()
}
