pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.config
import qs.services

FloatingWindow {
    id: win

    readonly property string initialPage: Quickshell.env("KRITTERIA_ISLAND_PAGE") ?? "media"

    title: "Kritteria Island Preview"
    implicitWidth: 440
    implicitHeight: 420
    color: Theme.surfaceContainerHighest

    Component.onCompleted: LyricsService.startDemo()
    Component.onDestruction: LyricsService.stopDemo()


    DynamicIsland {
        anchors.centerIn: parent
        width: implicitWidth
        height: implicitHeight
        pinnedOpen: true
        autoCloseEnabled: false
        page: win.initialPage
    }
}
