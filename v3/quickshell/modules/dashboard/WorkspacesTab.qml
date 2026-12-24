import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Hyprland
import "../../theme"

// Pestaña "Workspaces": resumen de que hay abierto en cada workspace.
GridLayout {
    id: root
    columns: 2
    columnSpacing: 10 * uiScale
    rowSpacing: 10 * uiScale

    property real uiScale: 1.0

    Repeater {
        model: Hyprland.workspaces

        delegate: Squircle {
            id: wsCard
            required property var modelData

            Layout.fillWidth: true
            Layout.preferredWidth: 240 * root.uiScale
            Layout.fillHeight: true
            Layout.minimumHeight: content.implicitHeight + 20 * root.uiScale
            radius: 22 * root.uiScale
            color: wsCard.modelData.focused ? Colors.accentSoft : (wsArea.containsMouse ? Colors.surfaceHover : Colors.surface)

            MouseArea {
                id: wsArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: wsCard.modelData.activate()
            }

            ColumnLayout {
                id: content
                anchors.fill: parent
                anchors.margins: 12 * root.uiScale
                spacing: 8 * root.uiScale

                RowLayout {
                    spacing: 8 * root.uiScale

                    Rectangle {
                        Layout.preferredWidth: 9 * root.uiScale
                        Layout.preferredHeight: 9 * root.uiScale
                        radius: width / 2
                        color: wsCard.modelData.focused ? Colors.accent : Colors.fg
                        opacity: wsCard.modelData.focused ? 1 : 0.4
                    }

                    UiText {
                        text: "Workspace " + wsCard.modelData.name
                        color: wsCard.modelData.focused ? Colors.accent : Colors.fg
                        font.pixelSize: 13 * root.uiScale
                        font.weight: Font.DemiBold
                    }
                }

                UiText {
                    visible: wsCard.modelData.toplevels.values.length === 0
                    text: "Vacío"
                    opacity: 0.4
                    font.pixelSize: 12 * root.uiScale
                }

                Repeater {
                    model: wsCard.modelData.toplevels.values

                    delegate: RowLayout {
                        id: winRow
                        required property var modelData
                        // XWayland toplevels no siempre traen `.wayland`
                        // poblado -- mismo guard que ya usa Workspaces.qml
                        // (bar) para el icono de cada pill.
                        readonly property string appId: winRow.modelData.wayland ? winRow.modelData.wayland.appId : ""
                        // Mismo fix que Workspaces.qml (bar): el appId no
                        // siempre es el nombre de icono real (VSCode es el
                        // caso claro), y `status === Image.Ready` no
                        // detecta el placeholder "imagen rota" que carga
                        // el tema cuando el nombre no existe -- hace falta
                        // `hasThemeIcon` + resolver via DesktopEntries.
                        readonly property string resolvedIconName: {
                            if (!winRow.appId)
                                return "";
                            const entry = DesktopEntries.byId(winRow.appId) || DesktopEntries.heuristicLookup(winRow.appId);
                            const name = entry ? entry.icon : winRow.appId;
                            return Quickshell.hasThemeIcon(name) ? name : "";
                        }

                        Layout.fillWidth: true
                        spacing: 6 * root.uiScale

                        IconImage {
                            id: winIcon
                            Layout.preferredWidth: 14 * root.uiScale
                            Layout.preferredHeight: 14 * root.uiScale
                            source: winRow.resolvedIconName ? Quickshell.iconPath(winRow.resolvedIconName) : ""
                            visible: winRow.resolvedIconName !== "" && status === Image.Ready
                        }

                        UiText {
                            visible: !winIcon.visible
                            text: "•"
                            opacity: 0.6
                            font.pixelSize: 12 * root.uiScale
                        }

                        UiText {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            text: winRow.modelData.title || "(sin titulo)"
                            opacity: 0.75
                            font.pixelSize: 12 * root.uiScale
                            elide: Text.ElideRight
                        }
                    }
                }
            }
        }
    }
}
