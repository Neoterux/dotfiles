import QtQuick
import QtQuick.Layouts
import "../../theme"

// Vista principal: calendario y discos. Los eventos solo si hay calendario externo.
ColumnLayout {
    id: root
    spacing: 10 * uiScale

    property real uiScale: 1.0

    CalendarEvents {
        id: calEvents
        visible: false
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 10 * root.uiScale

        DashboardCard {
            uiScale: root.uiScale
            Layout.fillHeight: true

            Calendar {
                Layout.fillWidth: true
                uiScale: root.uiScale
                eventDayKeys: calEvents.eventDayKeys
            }
        }

        DashboardCard {
            uiScale: root.uiScale
            Layout.preferredWidth: 310 * root.uiScale
            Layout.fillWidth: true
            Layout.fillHeight: true

            UiText {
                Layout.preferredHeight: 24 * root.uiScale
                verticalAlignment: Text.AlignVCenter
                text: "Discos"
                font.pixelSize: 14 * root.uiScale
                font.weight: Font.DemiBold
            }

            DiskUsageSection {
                Layout.fillWidth: true
                uiScale: root.uiScale
            }
        }
    }

    DashboardCard {
        uiScale: root.uiScale
        Layout.fillWidth: true
        visible: calEvents.provider !== "none"

        TodayEvents {
            Layout.fillWidth: true
            uiScale: root.uiScale
            todayEvents: calEvents.todayEvents
            statusText: calEvents.statusText
        }
    }
}
