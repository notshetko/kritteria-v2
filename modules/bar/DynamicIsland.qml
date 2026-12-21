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
    readonly property bool hasMedia: root.player !== null
        && (((root.player.trackTitle ?? "") !== "") || root.player.isPlaying)
    readonly property bool mediaPlaying: root.player !== null && root.player.isPlaying
    readonly property string artUrl: root.player?.trackArtUrl ?? ""
    property bool pinnedOpen: false
    property bool autoCloseEnabled: true
    property bool glanceVisible: hover.hovered
    property string page: ""

    readonly property bool recording: RecorderService.recording
    readonly property var activities: {
        const list = []
        if (root.hasMedia)
            list.push({
                id: "media",
                icon: "music_note",
                title: root.player.trackTitle || root.player.identity || "Reproductor",
                artUrl: root.artUrl
            })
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

    implicitWidth: root.vertical ? 34
        : (root.pinnedOpen ? 360 : root.glanceVisible ? root.glanceWidth : root.compactWidth)
    implicitHeight: root.vertical ? 34
        : (root.pinnedOpen ? panel.implicitHeight + 28 : root.glanceVisible ? 64 : 34)
    radius: root.pinnedOpen ? Theme.radiusXl : height / 2
    color: root.pinnedOpen ? Theme.islandExpandedBackground
        : root.glanceVisible ? Theme.islandHoverBackground
        : Theme.islandBackground
    border.width: 1
    border.color: Theme.islandBorder
    clip: true

    readonly property real compactWidth: Math.max(132, compactRow.implicitWidth + 20)
    readonly property real glanceWidth: Math.max(160, glanceRow.implicitWidth + 28)

    Behavior on implicitWidth { NumberAnimation { duration: 240; easing.type: Easing.OutQuint } }
    Behavior on implicitHeight { NumberAnimation { duration: 240; easing.type: Easing.OutQuint } }
    Behavior on color { ColorAnimation { duration: 180 } }

    HoverHandler { id: hover }

    onPinnedOpenChanged: {
        if (root.pinnedOpen)
            IslandState.open = true
        else if (IslandState.open)
            IslandState.open = false
    }

    Connections {
        target: IslandState
        function onOpenChanged() {
            if (!IslandState.open && root.pinnedOpen)
                root.pinnedOpen = false
        }
    }

    Timer {
        id: autoCloseTimer
        interval: 1000
        repeat: false
        running: root.autoCloseEnabled && root.pinnedOpen && !hover.hovered
        onTriggered: root.pinnedOpen = false
    }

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
        id: compactRow
        anchors.centerIn: parent
        spacing: 5
        visible: !root.glanceVisible && !root.pinnedOpen
        z: 1

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: !root.vertical
            text: Qt.formatDateTime(clock.date, "ddd, dd/MM")
            color: Theme.textSecondary
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 10
        }
        Rectangle {
            visible: !root.vertical
            width: 1
            height: 14
            anchors.verticalCenter: parent.verticalCenter
            color: Theme.separator
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(clock.date, "hh:mm")
            color: Theme.textPrimary
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 12
            font.weight: Font.DemiBold
        }
        IslandCover {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.hasMedia && !root.vertical
            size: 24
            source: root.artUrl
        }
        IslandVisualizer {
            anchors.verticalCenter: parent.verticalCenter
            visible: Config.options.island.showVisualizer && root.mediaPlaying && !root.vertical
            bars: 5
            barWidth: 2
            barSpacing: 2
            maxBarHeight: 12
            minBarHeight: 2
            barOpacity: 0.55
        }
        Rectangle {
            visible: !root.hasMedia && (root.activities.length > 0 || NotificationService.count > 0) && !root.vertical
            width: 22
            height: 22
            radius: 7
            anchors.verticalCenter: parent.verticalCenter
            color: root.recording ? Theme.errorContainer : Theme.accentSoft

            Text {
                anchors.centerIn: parent
                text: root.recording ? "fiber_manual_record"
                    : NotificationService.count > 0 ? "notifications" : (root.activities[0]?.icon ?? "")
                font.family: Config.options.appearance.iconFontFamily
                font.pixelSize: 14
                color: root.recording ? Theme.errorContainerText : Theme.accent
            }
        }
    }

    // Hover (glance)
    Row {
        id: glanceRow
        anchors.fill: parent
        anchors.leftMargin: 14
        anchors.rightMargin: 14
        spacing: 8
        visible: root.glanceVisible && !root.pinnedOpen && !root.vertical
        z: 1

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(clock.date, "hh:mm")
            color: Theme.textPrimary
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 12
            font.weight: Font.DemiBold
        }
        Rectangle {
            width: 1
            height: 20
            anchors.verticalCenter: parent.verticalCenter
            color: Theme.separator
        }
        Repeater {
            model: root.activities
            delegate: IslandActivity {
                required property var modelData
                anchors.verticalCenter: parent ? parent.verticalCenter : undefined
                icon: modelData.icon
                title: modelData.title
                artUrl: modelData.artUrl ?? ""
                onActivated: {
                    root.page = modelData.id === "media" ? "media" : "controls"
                    root.pinnedOpen = true
                }
            }
        }
        IslandVisualizer {
            anchors.verticalCenter: parent.verticalCenter
            visible: Config.options.island.showVisualizer && root.mediaPlaying
            bars: 6
            barWidth: 2
            barSpacing: 2
            maxBarHeight: 14
            minBarHeight: 2
            barOpacity: 0.55
        }
        Text {
            visible: root.activities.length === 0
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(clock.date, "ddd, dd MMMM yyyy")
            color: Theme.textSecondary
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 11
        }
    }

    // Panel fijado
    Column {
        id: panel
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 14
        spacing: 10
        visible: root.pinnedOpen && !root.vertical

        Item {
            width: parent.width
            height: 28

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
                    width: 26
                    height: 26
                    radius: 9
                    color: root.activePage === pageId ? Theme.accentSoft
                        : (tabArea.containsMouse ? Theme.hoverBackground : "transparent")
                    Behavior on color { ColorAnimation { duration: 120 } }
                    Text {
                        anchors.centerIn: parent
                        text: parent.glyph
                        font.family: Config.options.appearance.iconFontFamily
                        font.pixelSize: 16
                        color: root.activePage === parent.pageId ? Theme.accent : Theme.textSecondary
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
                    width: 26
                    height: 26
                    radius: 9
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
