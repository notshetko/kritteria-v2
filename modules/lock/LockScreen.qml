pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services

Scope {
    id: root

    property Component lockSurface: WlSessionLockSurface {
        color: Theme.background
        LockView {
            anchors.fill: parent
        }
    }

    WlSessionLock {
        id: sessionLock
        locked: LockState.locked
        surface: root.lockSurface
    }
}
