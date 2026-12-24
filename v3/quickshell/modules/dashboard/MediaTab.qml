import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import "../../theme"

// Pestaña "Media": control MPRIS (Spotify, browsers, mpv, lo que sea que
// hable el protocolo). Si no hay ningun reproductor activo, muestra un
// estado vacio en vez de quedar en blanco.
Item {
    id: root

    property real uiScale: 1.0
    implicitWidth: 360 * uiScale
    implicitHeight: player ? 190 * uiScale : 90 * uiScale

    readonly property var players: Mpris.players.values
    readonly property var player: players.length > 0 ? players[0] : null

    function fmtTime(secs) {
        if (!secs || secs < 0)
            return "0:00";
        const m = Math.floor(secs / 60);
        const s = Math.floor(secs % 60);
        return m + ":" + (s < 10 ? "0" : "") + s;
    }

    ColumnLayout {
        anchors.centerIn: parent
        visible: !root.player
        spacing: 10 * root.uiScale

        UiIcon {
            Layout.alignment: Qt.AlignHCenter
            text: "\u{f0387}"
            opacity: 0.4
            font.pixelSize: 34 * root.uiScale
        }

        UiText {
            Layout.alignment: Qt.AlignHCenter
            text: "Nada sonando"
            opacity: 0.5
            font.pixelSize: 13 * root.uiScale
        }
    }

    // Tarjeta con tinte del acento, mismo criterio visual que MetricCard
    // (Performance) y los drawers de red/bluetooth -- consistencia con el
    // resto del dashboard en vez de controles sueltos flotando.
    Squircle {
        anchors.fill: parent
        visible: !!root.player
        radius: 24 * root.uiScale
        color: Colors.surface

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 16 * root.uiScale
            spacing: 14 * root.uiScale

            RowLayout {
                Layout.fillWidth: true
                spacing: 14 * root.uiScale

                Squircle {
                    Layout.preferredWidth: 68 * root.uiScale
                    Layout.preferredHeight: 68 * root.uiScale
                    radius: 18 * root.uiScale
                    color: Colors.surface
                    clip: true

                    Image {
                        anchors.fill: parent
                        source: root.player ? root.player.trackArtUrl : ""
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        visible: status === Image.Ready
                    }

                    UiIcon {
                        anchors.centerIn: parent
                        visible: !root.player || root.player.trackArtUrl === ""
                        text: "\u{f0387}"
                        opacity: 0.4
                        font.pixelSize: 22 * root.uiScale
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 3 * root.uiScale

                    UiText {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        text: root.player ? root.player.trackTitle : ""
                        font.pixelSize: 15 * root.uiScale
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                    }

                    UiText {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        text: root.player ? root.player.trackArtist : ""
                        color: Colors.accent
                        font.pixelSize: 12 * root.uiScale
                        elide: Text.ElideRight
                    }

                    UiText {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        text: root.player ? root.player.trackAlbum : ""
                        opacity: 0.5
                        font.pixelSize: 11 * root.uiScale
                        elide: Text.ElideRight
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4 * root.uiScale

                Rectangle {
                    Layout.fillWidth: true
                    height: 5 * root.uiScale
                    radius: height / 2
                    color: Colors.surface

                    Rectangle {
                        readonly property real frac: (root.player && root.player.length > 0) ? Math.max(0, Math.min(1, root.player.position / root.player.length)) : 0
                        width: parent.width * frac
                        height: parent.height
                        radius: parent.radius
                        color: Colors.accent
                    }
                }

                RowLayout {
                    Layout.fillWidth: true

                    UiText {
                        text: root.player ? root.fmtTime(root.player.position) : "0:00"
                        opacity: 0.5
                        font.pixelSize: 10 * root.uiScale
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    UiText {
                        text: root.player ? root.fmtTime(root.player.length) : "0:00"
                        opacity: 0.5
                        font.pixelSize: 10 * root.uiScale
                    }
                }
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 22 * root.uiScale

                Item {
                    Layout.preferredWidth: 34 * root.uiScale
                    Layout.preferredHeight: 34 * root.uiScale

                    Rectangle {
                        anchors.fill: parent
                        radius: width / 2
                        color: prevArea.containsMouse ? Colors.surfaceHover : "transparent"

                        Behavior on color {
                            ColorAnimation { duration: 100 }
                        }
                    }

                    UiIcon {
                        anchors.centerIn: parent
                        text: "\u{f04ae}"
                        opacity: root.player && root.player.canGoPrevious ? 1 : 0.3
                        font.pixelSize: 21 * root.uiScale
                    }

                    MouseArea {
                        id: prevArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: if (root.player && root.player.canGoPrevious)
                            root.player.previous()
                    }
                }

                Item {
                    Layout.preferredWidth: 46 * root.uiScale
                    Layout.preferredHeight: 46 * root.uiScale

                    Rectangle {
                        anchors.fill: parent
                        radius: width / 2
                        color: playArea.containsMouse ? Qt.lighter(Colors.accent, 1.15) : Colors.accent

                        Behavior on color {
                            ColorAnimation { duration: 100 }
                        }
                    }

                    UiIcon {
                        anchors.centerIn: parent
                        text: (root.player && root.player.isPlaying) ? "\u{f03e4}" : "\u{f040a}"
                        color: Colors.textDark
                        font.pixelSize: 25 * root.uiScale
                    }

                    MouseArea {
                        id: playArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: if (root.player)
                            root.player.togglePlaying()
                    }
                }

                Item {
                    Layout.preferredWidth: 34 * root.uiScale
                    Layout.preferredHeight: 34 * root.uiScale

                    Rectangle {
                        anchors.fill: parent
                        radius: width / 2
                        color: nextArea.containsMouse ? Colors.surfaceHover : "transparent"

                        Behavior on color {
                            ColorAnimation { duration: 100 }
                        }
                    }

                    UiIcon {
                        anchors.centerIn: parent
                        text: "\u{f04ad}"
                        opacity: root.player && root.player.canGoNext ? 1 : 0.3
                        font.pixelSize: 21 * root.uiScale
                    }

                    MouseArea {
                        id: nextArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: if (root.player && root.player.canGoNext)
                            root.player.next()
                    }
                }
            }
        }
    }
}
