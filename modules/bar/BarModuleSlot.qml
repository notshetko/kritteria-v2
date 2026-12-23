pragma ComponentBehavior: Bound

import QtQuick
import qs.modules.bar
import qs.modules.botones
import qs.modules.reloj
import qs.modules.teclado
import qs.modules.workspaces

Loader {
    id: root

    required property string moduleId
    property bool vertical: false

    active: sourceComponent !== null
    sourceComponent: {
        switch (moduleId) {
            case "workspaces": return workspacesComp
            case "specialWorkspaces": return specialWorkspacesComp
            case "activeWindow": return activeWindowComp
            case "dynamicIsland": return dynamicIslandComp
            case "clock": return clockComp
            case "keyboard": return keyboardComp
            case "utilities": return utilitiesComp
            case "clockWave": return clockWaveComp
            case "system": return systemComp
            default: return null
        }
    }

    Component {
        id: workspacesComp
        Workspaces { vertical: root.vertical }
    }

    Component {
        id: specialWorkspacesComp
        SpecialWorkspaces { vertical: root.vertical }
    }

    Component {
        id: activeWindowComp
        ActiveWindow { vertical: root.vertical }
    }

    Component {
        id: dynamicIslandComp
        DynamicIsland { vertical: root.vertical }
    }

    Component {
        id: clockComp
        Reloj { vertical: root.vertical }
    }

    Component {
        id: keyboardComp
        Teclado {}
    }

    Component {
        id: utilitiesComp
        BotonesUtilidad { vertical: root.vertical }
    }

    Component {
        id: clockWaveComp
        ClockWave { vertical: root.vertical }
    }

    Component {
        id: systemComp
        SystemButtons { vertical: root.vertical }
    }
}
