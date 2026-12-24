import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import "../../theme"

// Buscador de apps estilo Spotlight: caja grande y lista corta. Flechas para
// moverse, Enter abre, Escape cierra.
ColumnLayout {
    id: root
    spacing: 0

    property real uiScale: 1.0
    readonly property real rowHeight: 48 * uiScale
    readonly property int maxRows: 7
    // Alto maximo, para que la ventana no cambie de tamaño al filtrar.
    readonly property real fullHeight: search.implicitHeight + 1 + maxRows * rowHeight + 16 * uiScale

    signal closeRequested

    readonly property var allApps: DesktopEntries.applications.values.filter(e => !e.noDisplay).sort((a, b) => a.name.localeCompare(b.name))
    readonly property var filtered: {
        const q = searchField.text.trim().toLowerCase();
        if (!q)
            return allApps;
        // Primero los que empiezan asi, despues los que lo contienen.
        const rank = e => {
            const name = (e.name || "").toLowerCase();
            if (name.startsWith(q))
                return 0;
            if (name.split(/[\s-]+/).some(w => w.startsWith(q)))
                return 1;
            return name.includes(q) ? 2 : (e.genericName || "").toLowerCase().includes(q) ? 3 : 4;
        };
        return allApps.map(e => [rank(e), e]).filter(p => p[0] < 4).sort((a, b) => a[0] - b[0]).map(p => p[1]);
    }

    // Cada app en su propio scope de systemd (ver hypr/scripts/app-scope);
    // las de terminal siguen por execute(), que sabe abrirles la terminal.
    readonly property string appScope: Quickshell.env("HOME") + "/.config/hypr/scripts/app-scope"

    function launch(entry) {
        if (!entry)
            return;
        if (entry.runInTerminal || entry.command.length === 0)
            entry.execute();
        else
            Quickshell.execDetached({
                command: [appScope].concat(entry.command),
                workingDirectory: entry.workingDirectory
            });
        root.closeRequested();
    }

    function focusSearch() {
        searchField.forceActiveFocus();
    }

    // hasThemeIcon antes de armar el source: image://icon/ nunca falla, devuelve
    // el cuadriculado. Y hasThemeIcon("") da true.
    function iconFor(name) {
        for (const n of [name, "application-x-executable"]) {
            if (n && Quickshell.hasThemeIcon(n))
                return Quickshell.iconPath(n);
        }
        return "";
    }

    Item {
        id: search
        Layout.fillWidth: true
        implicitHeight: 64 * root.uiScale

        UiIcon {
            id: lens
            anchors.verticalCenter: parent.verticalCenter
            x: 22 * root.uiScale
            text: "\u{f0349}"
            color: Colors.accent
            font.pixelSize: 26 * root.uiScale
        }

        TextInput {
            id: searchField
            anchors.left: lens.right
            anchors.leftMargin: 14 * root.uiScale
            anchors.right: parent.right
            anchors.rightMargin: 22 * root.uiScale
            anchors.verticalCenter: parent.verticalCenter
            color: Colors.fg
            selectionColor: Colors.accent
            selectedTextColor: Colors.textDark
            font.family: Colors.fontFamily
            font.pixelSize: 22 * root.uiScale
            clip: true
            onTextChanged: list.currentIndex = 0

            Keys.onReturnPressed: root.launch(root.filtered[list.currentIndex])
            Keys.onEnterPressed: root.launch(root.filtered[list.currentIndex])
            Keys.onEscapePressed: root.closeRequested()
            Keys.onDownPressed: list.incrementCurrentIndex()
            Keys.onUpPressed: list.decrementCurrentIndex()
            Keys.onTabPressed: list.incrementCurrentIndex()
            Keys.onBacktabPressed: list.decrementCurrentIndex()

            UiText {
                visible: searchField.text.length === 0
                text: "Buscar"
                opacity: 0.55
                font.pixelSize: searchField.font.pixelSize
            }
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 1
        color: Colors.outline
    }

    ListView {
        id: list
        Layout.fillWidth: true
        Layout.margins: 8 * root.uiScale
        implicitHeight: Math.max(1, Math.min(root.maxRows, count)) * root.rowHeight
        model: root.filtered
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        // Solo arma las filas que se ven.
        reuseItems: true
        highlightMoveDuration: 160
        highlightResizeDuration: 0
        highlight: Squircle {
            radius: 20 * root.uiScale
            color: Colors.accent
            visible: list.count > 0
        }

        delegate: Item {
            id: row
            required property var modelData
            required property int index
            readonly property bool current: ListView.isCurrentItem

            width: list.width
            height: root.rowHeight

            IconImage {
                id: icon
                x: 12 * root.uiScale
                anchors.verticalCenter: parent.verticalCenter
                implicitSize: 30 * root.uiScale
                source: root.iconFor(row.modelData.icon)
                visible: source !== ""
            }

            UiText {
                id: name
                x: 54 * root.uiScale
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, row.width - x - 12 * root.uiScale)
                text: row.modelData.name
                color: row.current ? Colors.textDark : Colors.fg
                font.pixelSize: 14.5 * root.uiScale
                font.weight: row.current ? Font.DemiBold : Font.Normal
                elide: Text.ElideRight
            }

            UiText {
                anchors.left: name.right
                anchors.leftMargin: 10 * root.uiScale
                anchors.right: parent.right
                anchors.rightMargin: 14 * root.uiScale
                anchors.baseline: name.baseline
                horizontalAlignment: Text.AlignRight
                text: row.modelData.genericName || ""
                color: row.current ? Colors.textDark : Colors.fg
                opacity: row.current ? 0.75 : 0.6
                font.pixelSize: 11.5 * root.uiScale
                elide: Text.ElideRight
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                // positionChanged y no entered: al filtrar, las filas pasan solas bajo el mouse.
                onPositionChanged: list.currentIndex = row.index
                onClicked: root.launch(row.modelData)
            }
        }

        UiText {
            anchors.centerIn: parent
            visible: list.count === 0
            text: "Sin resultados"
            opacity: 0.5
            font.pixelSize: 13 * root.uiScale
        }
    }
}
