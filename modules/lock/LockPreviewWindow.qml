pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.config

FloatingWindow {
    id: win

    title: "Kritteria Lock Preview"
    implicitWidth: 1280
    implicitHeight: 800
    color: Theme.background

    LockView {
        anchors.fill: parent
    }
}
