pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.config
import qs.services
import qs.modules.lyrics

FloatingWindow {
    id: win

    title: "Kritteria Lyrics Preview"
    implicitWidth: 480
    implicitHeight: 260
    color: Theme.background

    Component.onCompleted: LyricsService.startDemo()
    Component.onDestruction: LyricsService.stopDemo()

    Rectangle {
        anchors.fill: parent
        radius: 24
        color: Theme.islandExpandedBackground
        border.width: 1
        border.color: Theme.islandBorder
    }

    LyricsWidget {
        anchors.fill: parent
        anchors.margins: 20
    }
}
