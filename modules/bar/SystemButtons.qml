import Quickshell
import QtQuick
import qs.modules.botones

Row {
    id: root
    spacing: 2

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
        resaltado: false
        onClic: Quickshell.execDetached(["wlogout"])
    }
}
