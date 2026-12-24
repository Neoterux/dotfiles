pragma Singleton
import QtQuick

// Paleta "Brasa": negro calido, con rojo y amarillo solo para lo activo.
QtObject {
    // Inter (adwaita-fonts); si falta, la de los iconos.
    readonly property string fontFamily: Qt.fontFamilies().includes("Adwaita Sans") ? "Adwaita Sans" : iconFont
    readonly property string iconFont: "JetBrainsMono Nerd Font"

    readonly property color bg: "#141010"
    readonly property color fg: "#f6eee3"
    readonly property color textDark: "#1c0e08"
    readonly property color red: "#ff4a3d"
    readonly property color yellow: "#ffc531"
    readonly property color accent: yellow

    // Islas de la barra y tarjetas flotantes, sobre el blur del compositor.
    readonly property color glass: Qt.rgba(bg.r, bg.g, bg.b, 0.50)
    readonly property color outline: Qt.rgba(fg.r, fg.g, fg.b, 0.10)
    readonly property color fgMuted: Qt.rgba(fg.r, fg.g, fg.b, 0.70)
    readonly property color fgFaint: Qt.rgba(fg.r, fg.g, fg.b, 0.25)
    readonly property color surface: Qt.rgba(fg.r, fg.g, fg.b, 0.06)
    readonly property color surfaceHover: Qt.rgba(fg.r, fg.g, fg.b, 0.13)
    readonly property color track: Qt.rgba(fg.r, fg.g, fg.b, 0.10)
    readonly property color accentSoft: Qt.rgba(accent.r, accent.g, accent.b, 0.15)

    readonly property color network: "#ff5d50"
    readonly property color cpu: yellow
    readonly property color memory: "#ff9a3c"
    readonly property color netDown: "#7fb4cf"
    readonly property color netUp: "#ff7d6b"
    readonly property color diskRead: "#7fb4cf"
    readonly property color diskWrite: "#ff9a3c"
    // Programas, kernel, GPU, drivers: distinguibles tambien con daltonismo.
    readonly property var memoryParts: ["#e8ab20", "#4a8fd0", "#d93a2e", "#e8dccb"]

    readonly property color statusUp: "#a5c46b"
    readonly property color statusDegraded: "#ffc531"
    readonly property color statusDown: "#ff4a3d"
    readonly property color statusUnknown: "#8a7f76"
}
