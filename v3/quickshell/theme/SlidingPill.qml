import QtQuick

// Resaltado unico que se desliza de un item a otro; el borde de adelante sale primero.
Squircle {
    id: root

    property Item target: null
    // Posicion del contenedor de los items respecto del nuestro.
    property real offset: 0
    property real fromX: 0
    property real fromWidth: 0
    property real lead: 1
    property real trail: 1

    readonly property real toX: target ? target.x : fromX
    readonly property real toWidth: target ? target.width : fromWidth
    readonly property bool rightward: toX >= fromX
    readonly property real startX: fromX + (toX - fromX) * (rightward ? trail : lead)
    readonly property real endX: fromX + fromWidth + (toX + toWidth - fromX - fromWidth) * (rightward ? lead : trail)

    x: offset + startX
    width: Math.max(height * 0.6, endX - startX)

    function moveTo(item) {
        if (item === root.target)
            return;
        if (!root.target || !item) {
            root.target = item;
            return;
        }
        const x0 = root.startX, w0 = root.endX - root.startX;
        slide.stop();
        root.lead = root.trail = 0;
        root.fromX = x0;
        root.fromWidth = w0;
        root.target = item;
        slide.start();
    }

    ParallelAnimation {
        id: slide
        Spring { target: root; property: "lead"; to: 1; duration: 380 }
        Spring { target: root; property: "trail"; to: 1; duration: 520 }
    }
}
