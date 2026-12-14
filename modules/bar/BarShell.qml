pragma ComponentBehavior: Bound

import Quickshell
import QtQuick
import qs.modules.bar
import qs.modules.desktop
import qs.modules.lock
import qs.modules.overview
import qs.modules.screenshot

Scope {
    id: root

    Variants {
        model: Quickshell.screens
        delegate: BarPanel {
            required property var modelData
            monitor: modelData
        }
    }

    Variants {
        model: Quickshell.screens
        delegate: DesktopLayer {
            required property var modelData
            monitor: modelData
        }
    }

    LockScreen {}
    Overview {}
    RegionSelectorOverlay {}
}
