import Quickshell
import QtQuick

Scope {
    id: root

    BarConfig { id: barConfig }

    Variants {
        model: Quickshell.screens
        delegate: BarPanel {
            required property var modelData
            monitor: modelData
            settings: root.barConfig
        }
    }
}
