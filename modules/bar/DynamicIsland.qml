pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import qs.config
import qs.services
import qs.modules.bar.island

Rectangle {
    id: root

    property bool vertical: false

    readonly property var players: Mpris.players.values
    property string selectedPlayerId: ""
    readonly property var player: {
        const selected = root.players.find(p => p.identity === root.selectedPlayerId)
        return selected ?? root.players.find(p => p.isPlaying) ?? root.players[0] ?? null
    }
    property bool pinnedOpen: false
    property bool glanceVisible: hover.hovered
    property string page: ""

    readonly property bool recording: RecorderService.recording
    readonly property var activities: {
        const list = []
        if (root.player && ((root.player.trackTitle ?? "") !== "" || root.player.isPlaying))
            list.push({ id: "media", icon: "music_note", title: root.player.trackTitle || root.player.identity || "Reproductor" })
        if (root.recording)
            list.push({ id: "recording", icon: "fiber_manual_record", title: "Grabación de pantalla" })
        return list
    }
    property string selectedActivity: ""

    readonly property string activePage: {
        if (root.page !== "")
            return root.page
        if (root.player && root.player.isPlaying)
            return "media"
        if (NotificationService.count > 0)
            return "notifications"
        return "controls"
    }

    implicitWidth: root.vertical ? 40
        : (root.pinnedOpen ? 360 : root.glanceVisible ? 300 : 154)
    implicitHeight: root.vertical ? 40
        : (root.pinnedOpen ? panel.implicitHeight + 24 : root.glanceVisible ? 76 : 40)
    radius: root.pinnedOpen ? Config.options.appearance.cornerRadius : height / 2
    color: root.pinnedOpen ? Theme.islandExpandedBackground
        : root.glanceVisible ? Theme.islandHoverBackground
        : Theme.islandBackground
    border.width: 1
    border.color: Theme.islandBorder
    clip: true

    Behavior on implicitWidth { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }
    Behavior on implicitHeight { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }
    Behavior on color { ColorAnimation { duration: 180 } }

    HoverHandler { id: hover }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    MouseArea {
        anchors.fill: parent
        z: 0
        acceptedButtons: Qt.LeftButton
        onClicked: {
            if (!root.pinnedOpen)
                root.pinnedOpen = true
        }
    }

    // Compacta
    Row {
        anchors.centerIn: parent
        spacing: 8
        visible: !root.glanceVisible && !root.pinnedOpen
        z: 1

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: !root.vertical
            text: Qt.formatDateTime(clock.date, "ddd, dd/MM")
            color: Theme.textSecondary
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 11
        }
        Rectangle {
            visible: !root.vertical
            width: 1; height: 18
            anchors.verticalCenter: parent.verticalCenter
            color: Theme.separator
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(clock.date, "hh:mm")
            color: Theme.textPrimary
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 13
            font.weight: Font.DemiBold
        }
        Text {
            visible: (root.activities.length > 0 || NotificationService.count > 0) && !root.vertical
            anchors.verticalCenter: parent.verticalCenter
            text: root.recording ? "fiber_manual_record"
                : NotificationService.count > 0 ? "notifications" : (root.activities[0]?.icon ?? "")
            font.family: Config.options.appearance.iconFontFamily
            font.pixelSize: 16
            color: root.recording ? Theme.danger : Theme.accent
        }
    }

    // Hover (glance)
    Row {
        anchors.fill: parent
        anchors.leftMargin: 14
        anchors.rightMargin: 14
        spacing: 9
        visible: root.glanceVisible && !root.pinnedOpen && !root.vertical
        z: 1

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(clock.date, "hh:mm")
            color: Theme.textPrimary
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 13
            font.weight: Font.DemiBold
        }
        Rectangle {
            width: 1; height: 22
            anchors.verticalCenter: parent.verticalCenter
            color: Theme.separator
        }
        Repeater {
            model: root.activities
            delegate: IslandActivity {
                required property var modelData
                anchors.verticalCenter: parent.verticalCenter
                icon: modelData.icon
                title: modelData.title
                onActivated: {
                    root.page = modelData.id === "media" ? "media" : "controls"
                    root.pinnedOpen = true
                }
            }
        }
        Text {
            visible: root.activities.length === 0
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(clock.date, "ddd, dd MMMM yyyy")
            color: Theme.textSecondary
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 12
        }
    }

    // Panel fijado
    Column {
        id: panel
        anchors.fill: parent
        anchors.margins: 12
        spacing: 8
        visible: root.pinnedOpen && !root.vertical

        Item {
            width: parent.width
            height: 26

            Row {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                spacing: 6
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Qt.formatDateTime(clock.date, "ddd dd MMM · hh:mm")
                    color: Theme.textPrimary
                    font.family: Config.options.appearance.fontFamily
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                }
            }

            Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4

                component TabButton: Rectangle {
                    required property string pageId
                    required property string glyph
                    width: 24
                    height: 24
                    radius: 8
                    color: root.activePage === pageId ? Theme.accent
                        : (tabArea.containsMouse ? Theme.hoverBackground : "transparent")
                    Behavior on color { ColorAnimation { duration: 120 } }
                    Text {
                        anchors.centerIn: parent
                        text: parent.glyph
                        font.family: Config.options.appearance.iconFontFamily
                        font.pixelSize: 16
                        color: root.activePage === parent.pageId ? Theme.accentText : Theme.textSecondary
                    }
                    MouseArea {
                        id: tabArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.page = parent.pageId
                    }
                }

                TabButton { pageId: "media"; glyph: "music_note" }
                TabButton { pageId: "controls"; glyph: "tune" }
                TabButton { pageId: "notifications"; glyph: "notifications" }

                Rectangle {
                    width: 24; height: 24
                    radius: 8
                    color: closeArea.containsMouse ? Theme.hoverBackground : "transparent"
                    Text {
                        anchors.centerIn: parent
                        text: "close"
                        font.family: Config.options.appearance.iconFontFamily
                        font.pixelSize: 15
                        color: Theme.textSecondary
                    }
                    MouseArea {
                        id: closeArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.pinnedOpen = false
                    }
                }
            }
        }

        Rectangle { width: parent.width; height: 1; color: Theme.separator }

        Loader {
            id: pageLoader
            width: parent.width
            height: item ? item.implicitHeight : 0

            sourceComponent: {
                switch (root.activePage) {
                    case "media": return mediaPage
                    case "notifications": return notificationsPage
                    default: return controlsPage
                }
            }
        }
    }

    Component {
        id: mediaPage
        IslandMediaPage {
            player: root.player
        }
    }
    Component {
        id: controlsPage
        IslandControlsPage {}
    }
    Component {
        id: notificationsPage
        IslandNotificationsPage {}
    }

    onActivitiesChanged: {
        if (!root.activities.some(activity => activity.id === root.selectedActivity))
            root.selectedActivity = root.activities[0]?.id ?? ""
    }
}
