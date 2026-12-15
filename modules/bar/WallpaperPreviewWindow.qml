pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.config
import qs.modules.bar.island

FloatingWindow {
    id: win

    title: "Kritteria Wallpaper Preview"
    implicitWidth: 380
    implicitHeight: 140
    color: Theme.background

    Rectangle {
        anchors.fill: parent
        radius: 24
        color: Theme.islandExpandedBackground
        border.width: 1
        border.color: Theme.islandBorder
    }

    WallpaperSection {
        anchors.fill: parent
        anchors.margins: 16
    }
}
