import QtQuick

// Rectangle de esquinas continuas. Con potencia 4 el radio se ve como ~0.6 de uno circular.
ShaderEffect {
    property color color: "transparent"
    property real radius: Math.min(width, height) / 2
    // Admite menos de 1px: se dibuja mas tenue.
    property real strokeWidth: 0
    property color strokeColor: "transparent"
    readonly property vector2d size: Qt.vector2d(width, height)

    fragmentShader: Qt.resolvedUrl("../shaders/squircle.frag.qsb")
}
