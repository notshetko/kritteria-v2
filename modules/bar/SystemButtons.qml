pragma ComponentBehavior: Bound

import Quickshell
import QtQuick
import qs.modules.botones

Grid {
    id: root

    property bool vertical: false

    columns: vertical ? 1 : 4
    spacing: 2
    verticalItemAlignment: Grid.AlignVCenter
    horizontalItemAlignment: Grid.AlignHCenter

    BotonIcono {
        icono: "volume_up"
        onClic: Quickshell.execDetached(["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"])
    }
    BotonIcono {
        icono: "wifi"
        onClic: Quickshell.execDetached(["nm-connection-editor"])
    }
    BotonIcono {
        icono: "bluetooth"
        onClic: Quickshell.execDetached(["blueman-manager"])
    }
    BotonIcono {
        icono: "power_settings_new"
        onClic: Quickshell.execDetached(["wlogout"])
    }
}
