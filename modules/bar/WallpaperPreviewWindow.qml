pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.config
import qs.modules.bar.island

FloatingWindow {
    id: win

    title: "Kritteria Wallpaper Preview"
    implicitWidth: 380
    implicitHeight: 200
    color: "#0f0f16"

    Rectangle {
        anchors.fill: parent
        radius: 18
        color: Theme.islandBackground
        border.width: 1
        border.color: Theme.islandBorder
    }

    WallpaperSection {
        anchors.fill: parent
        anchors.margins: 16
    }
}
