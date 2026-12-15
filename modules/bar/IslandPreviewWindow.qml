pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.config
import qs.services

FloatingWindow {
    id: win

    title: "Kritteria Island Preview"
    implicitWidth: 400
    implicitHeight: 300
    color: "#0f0f16"

    Component.onCompleted: LyricsService.startDemo()
    Component.onDestruction: LyricsService.stopDemo()

    Rectangle {
        anchors.fill: parent
        radius: 18
        color: Theme.islandBackground
        border.width: 1
        border.color: Theme.islandBorder
    }

    DynamicIsland {
        anchors.centerIn: parent
        width: implicitWidth
        height: implicitHeight
        pinnedOpen: true
        page: "media"
    }
}
