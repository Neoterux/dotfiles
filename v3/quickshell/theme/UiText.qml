import QtQuick

// Texto de la interfaz; cifras de ancho fijo para que nada salte al cambiar.
Text {
    color: Colors.fg
    font.family: Colors.fontFamily
    font.features: ({ "tnum": 1 })
}
