import QtQuick
import QtQuick.Layouts
import "../../theme"

// Panel del reloj: calendario y discos adelante, el resto detras de iconos.
ColumnLayout {
    id: root
    spacing: 14 * uiScale

    property real uiScale: 1.0

    readonly property var tabs: [
        { name: "Dashboard", icon: "\u{f0a1d}" },
        { name: "Media", icon: "\u{f0387}" },
        { name: "Performance", icon: "\u{f04c5}" },
        { name: "Workspaces", icon: "\u{f1487}" },
        { name: "Servers", icon: "\u{f048b}" },
    ]
    property int currentTab: 0

    Squircle {
        Layout.alignment: Qt.AlignHCenter
        implicitWidth: tabRow.implicitWidth + 8 * root.uiScale
        implicitHeight: 38 * root.uiScale
        color: Colors.surface

        SlidingPill {
            id: indicator
            offset: tabRow.x
            anchors.verticalCenter: parent.verticalCenter
            height: tabRow.height
            color: Colors.surfaceHover
        }

        RowLayout {
            id: tabRow
            anchors.centerIn: parent
            height: parent.height - 8 * root.uiScale
            spacing: 2 * root.uiScale

            Repeater {
                model: root.tabs

                delegate: Item {
                    id: tab
                    required property var modelData
                    required property int index
                    readonly property bool current: root.currentTab === tab.index

                    Layout.fillHeight: true
                    implicitWidth: (tab.current ? 40 * root.uiScale + name.implicitWidth + 7 * root.uiScale : 40 * root.uiScale)
                    clip: widthAnim.running
                    onCurrentChanged: if (current) indicator.moveTo(tab)
                    Component.onCompleted: if (current) indicator.moveTo(tab)

                    Behavior on implicitWidth {
                        Spring { id: widthAnim; easing.bezierCurve: Motion.smooth; duration: 380 }
                    }

                    Row {
                        id: label
                        x: 12 * root.uiScale
                        anchors.verticalCenter: parent.verticalCenter
                        scale: tabArea.pressed ? 0.92 : 1
                        Behavior on scale { Spring { easing.bezierCurve: Motion.bouncy; duration: 380 } }
                        spacing: 7 * root.uiScale

                        UiIcon {
                            anchors.verticalCenter: parent.verticalCenter
                            text: tab.modelData.icon
                            color: tab.current ? Colors.accent : (tabArea.containsMouse ? Colors.fg : Colors.fgMuted)
                            font.pixelSize: 16 * root.uiScale
                        }

                        UiText {
                            id: name
                            anchors.verticalCenter: parent.verticalCenter
                            opacity: tab.current ? 1 : 0
                            Behavior on opacity { NumberAnimation { duration: 180 } }
                            text: tab.modelData.name
                            font.pixelSize: 12.5 * root.uiScale
                            font.weight: Font.DemiBold
                        }
                    }

                    MouseArea {
                        id: tabArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.currentTab = tab.index
                    }
                }
            }
        }
    }

    Item {
        Layout.fillWidth: true
        implicitHeight: pageLoader.item ? pageLoader.item.implicitHeight : 0
        implicitWidth: pageLoader.item ? pageLoader.item.implicitWidth : 0

        Loader {
            id: pageLoader
            width: parent.width
            sourceComponent: [dashboardPage, mediaPage, performancePage, workspacesPage, serversPage][root.currentTab]

            // La pagina nueva entra desde el lado de su icono.
            property int last: -1
            property int direction: 1
            property real enter: 1
            opacity: 0.35 + 0.65 * enter
            x: (1 - enter) * direction * 22 * root.uiScale
            onLoaded: {
                direction = root.currentTab > last ? 1 : -1;
                if (last >= 0)
                    enterAnim.restart();
                last = root.currentTab;
            }

            Spring {
                id: enterAnim
                target: pageLoader
                property: "enter"
                from: 0
                to: 1
                easing.bezierCurve: Motion.smooth
                duration: 380
            }
        }
    }

    Component {
        id: dashboardPage
        DashboardTab { uiScale: root.uiScale }
    }

    Component {
        id: mediaPage
        MediaTab { uiScale: root.uiScale }
    }

    Component {
        id: performancePage
        PerformanceTab { uiScale: root.uiScale }
    }

    Component {
        id: workspacesPage
        WorkspacesTab { uiScale: root.uiScale }
    }

    Component {
        id: serversPage
        ServersTab { uiScale: root.uiScale }
    }
}
