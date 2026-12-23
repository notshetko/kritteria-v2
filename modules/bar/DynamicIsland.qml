pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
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
        return "controls"
    }

    implicitWidth: root.vertical ? 34
        : (root.pinnedOpen ? 388 : root.glanceVisible ? root.glanceWidth : root.compactWidth)
    implicitHeight: root.vertical ? 34
        : (root.pinnedOpen ? panel.implicitHeight + 28 : root.glanceVisible ? 50 : 36)
    radius: root.pinnedOpen ? 26 : height / 2
    color: root.pinnedOpen ? Theme.glass : (root.glanceVisible ? Theme.glassSoft : Theme.glass)
    border.width: 1
    border.color: root.pinnedOpen || root.glanceVisible ? Theme.glassBorderStrong : Theme.glassBorder
    clip: true

    readonly property real compactWidth: Math.max(168, compactRow.implicitWidth + 26)
    readonly property real glanceWidth: Math.max(200, glanceRow.implicitWidth + 30)

    Behavior on implicitWidth { NumberAnimation { duration: 240; easing.type: Easing.OutQuint } }
    Behavior on implicitHeight { NumberAnimation { duration: 240; easing.type: Easing.OutQuint } }
    Behavior on color { ColorAnimation { duration: 180 } }
    Behavior on radius { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

    HoverHandler { id: hover }

    onPinnedOpenChanged: {
        if (root.pinnedOpen)
            IslandState.open = true
        else {
            root.page = ""
            if (IslandState.open)
                IslandState.open = false
        }
    }

    Connections {
        target: IslandState
        function onOpenChanged() {
            if (!IslandState.open && root.pinnedOpen)
                root.pinnedOpen = false
        }
        function onRequestedPageChanged() {
            if (IslandState.requestedPage !== "" && !root.vertical) {
                root.page = IslandState.requestedPage
                root.pinnedOpen = true
                IslandState.open = true
                IslandState.requestedPage = ""
            }
        }
    }

    Timer {
        id: autoCloseTimer
        interval: 2200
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
            if (!root.pinnedOpen) {
                root.page = ""
                root.pinnedOpen = true
            }
        }
    }

    // Fondo desenfocado de la carátula en la vista expandida de música.
    Item {
        anchors.fill: parent
        visible: root.pinnedOpen && root.activePage === "media" && root.artUrl !== ""
        opacity: 0.55
        clip: true

        Image {
            id: backdropSource
            anchors.fill: parent
            source: root.artUrl
            fillMode: Image.PreserveAspectCrop
            visible: false
            asynchronous: true
        }

        MultiEffect {
            anchors.fill: parent
            source: backdropSource
            blurEnabled: true
            blur: 1.0
            blurMultiplier: 1.4
            saturation: -0.15
            brightness: 0.55
        }

        Rectangle {
            anchors.fill: parent
            color: Theme.glass
            opacity: 0.28
        }
    }

    // Compacta
    Row {
        id: compactRow
        anchors.centerIn: parent
        spacing: 7
        visible: !root.glanceVisible && !root.pinnedOpen
        z: 1

        IslandCover {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.hasMedia && !root.vertical
            size: 24
            source: root.artUrl
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.hasMedia && !root.vertical
            spacing: 0
            width: Math.min(130, titleText.implicitWidth)
            Text {
                id: titleText
                width: parent.width
                text: root.player?.trackTitle || "Reproduciendo"
                color: Theme.glassText
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 10
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }
            Text {
                width: parent.width
                text: root.player?.trackArtist || root.player?.identity || ""
                color: Theme.glassTextSecondary
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 8
                elide: Text.ElideRight
            }
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: !root.hasMedia && !root.vertical
            text: Qt.formatDateTime(clock.date, "ddd dd MMM · hh:mm")
            color: Theme.glassText
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 10
            font.weight: Font.DemiBold
        }
        IslandVisualizer {
            anchors.verticalCenter: parent.verticalCenter
            visible: Config.options.island.showVisualizer && root.mediaPlaying && !root.vertical
            bars: 7
            barWidth: 2.5
            barSpacing: 2
            maxBarHeight: 16
            minBarHeight: 2
            barOpacity: 0.6
            color: Theme.mint
        }
        Rectangle {
            visible: !root.hasMedia && (root.activities.length > 0 || NotificationService.count > 0 || root.recording) && !root.vertical
            width: 22
            height: 22
            radius: 8
            anchors.verticalCenter: parent.verticalCenter
            color: root.recording ? Qt.rgba(Theme.danger.r, Theme.danger.g, Theme.danger.b, 0.22)
                : (NotificationService.count > 0 ? Theme.mintSoft : Theme.glassCard)
            Text {
                anchors.centerIn: parent
                text: root.recording ? "fiber_manual_record"
                    : NotificationService.count > 0 ? "notifications" : (root.activities[0]?.icon ?? "")
                font.family: Config.options.appearance.iconFontFamily
                font.pixelSize: 14
                color: root.recording ? Theme.dangerGlass : Theme.mint
            }
        }
    }

    // Hover (glance)
    Row {
        id: glanceRow
        anchors.fill: parent
        anchors.leftMargin: 15
        anchors.rightMargin: 15
        spacing: 8
        visible: root.glanceVisible && !root.pinnedOpen && !root.vertical
        z: 1

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(clock.date, "hh:mm")
            color: Theme.glassText
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 12
            font.weight: Font.Bold
        }
        Rectangle {
            width: 1
            height: 18
            anchors.verticalCenter: parent.verticalCenter
            color: Theme.glassBorderStrong
        }
        IslandCover {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.hasMedia
            size: 26
            source: root.artUrl
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(150, implicitWidth)
            text: root.hasMedia ? (root.player?.trackTitle ?? "") : "Dynamic Island · clic para abrir"
            color: root.hasMedia ? Theme.glassText : Theme.glassTextSecondary
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 11
            font.weight: root.hasMedia ? Font.DemiBold : Font.Normal
            elide: Text.ElideRight
        }
        IslandVisualizer {
            anchors.verticalCenter: parent.verticalCenter
            visible: Config.options.island.showVisualizer && root.mediaPlaying
            bars: 6
            barWidth: 2
            barSpacing: 2
            maxBarHeight: 15
            minBarHeight: 2
            barOpacity: 0.65
            color: Theme.mint
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: !root.hasMedia && NotificationService.count > 0
            text: NotificationService.count + " avisos"
            color: Theme.mint
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 9
            font.weight: Font.DemiBold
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
        z: 2

        Item {
            width: parent.width
            height: 28

            Text {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                text: Qt.formatDateTime(clock.date, "ddd dd MMM · hh:mm")
                color: Theme.glassText
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }

            Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2

                component TabButton: Rectangle {
                    required property string pageId
                    required property string glyph
                    width: 27
                    height: 27
                    radius: 9
                    color: root.activePage === pageId ? Theme.mint : (tabArea.containsMouse ? Theme.glassCardHover : "transparent")
                    Behavior on color { ColorAnimation { duration: 120 } }
                    Text {
                        anchors.centerIn: parent
                        text: parent.glyph
                        font.family: Config.options.appearance.iconFontFamily
                        font.pixelSize: 16
                        color: root.activePage === parent.pageId ? Theme.mintText : Theme.glassTextSecondary
                    }
                    MouseArea {
                        id: tabArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.page = root.activePage === parent.pageId && root.page === parent.pageId ? "" : parent.pageId
                        }
                    }
                }

                TabButton { pageId: "media"; glyph: "music_note" }
                TabButton { pageId: "controls"; glyph: "tune" }
                TabButton { pageId: "calendar"; glyph: "calendar_month" }
                TabButton { pageId: "todos"; glyph: "checklist" }
                TabButton { pageId: "notifications"; glyph: "notifications" }

                Rectangle {
                    width: 27
                    height: 27
                    radius: 9
                    color: settingsArea.containsMouse ? Theme.mintSoft : "transparent"
                    Text {
                        anchors.centerIn: parent
                        text: "settings"
                        font.family: Config.options.appearance.iconFontFamily
                        font.pixelSize: 16
                        color: settingsArea.containsMouse ? Theme.mint : Theme.glassTextSecondary
                    }
                    MouseArea {
                        id: settingsArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.pinnedOpen = false
                            UiState.openSettings()
                        }
                    }
                }
                Rectangle {
                    width: 27
                    height: 27
                    radius: 9
                    color: closeArea.containsMouse ? Theme.glassCardHover : "transparent"
                    Text {
                        anchors.centerIn: parent
                        text: "close"
                        font.family: Config.options.appearance.iconFontFamily
                        font.pixelSize: 16
                        color: Theme.glassTextSecondary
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
                    case "calendar": return calendarPage
                    case "todos": return todosPage
                    default: return controlsPage
                }
            }
        }
    }

    Component { id: mediaPage; IslandMediaPage { player: root.player } }
    Component { id: controlsPage; IslandControlsPage {} }
    Component { id: notificationsPage; IslandNotificationsPage {} }
    Component { id: calendarPage; IslandCalendarPage {} }
    Component { id: todosPage; IslandTodosPage {} }

    onActivitiesChanged: {
        if (!root.activities.some(activity => activity.id === root.selectedActivity))
            root.selectedActivity = root.activities[0]?.id ?? ""
    }
}
