pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.config
import qs.services

Column {
    id: root

    spacing: 12

    Grid {
        id: toggles
        width: parent.width
        columns: 2
        rowSpacing: 10
        columnSpacing: 10

        QuickToggle {
            width: (toggles.width - toggles.columnSpacing) / 2
            icon: NetworkService.icon
            title: "Wi-Fi"
            subtitle: !NetworkService.wifiEnabled ? "Desactivado"
                : NetworkService.connected ? NetworkService.networkName
                : "Sin conexión"
            active: NetworkService.wifiEnabled
            onToggled: NetworkService.toggleWifi()
        }
        QuickToggle {
            width: (toggles.width - toggles.columnSpacing) / 2
            icon: "bluetooth"
            title: "Bluetooth"
            subtitle: !BluetoothService.enabled ? "Desactivado"
                : BluetoothService.connected ? BluetoothService.deviceName
                : "Sin dispositivos"
            active: BluetoothService.enabled
            onToggled: BluetoothService.togglePower()
        }
        QuickToggle {
            width: (toggles.width - toggles.columnSpacing) / 2
            icon: BatteryService.icon
            title: BatteryService.present ? BatteryService.percentage + "%" : "Sin batería"
            subtitle: BatteryService.charging ? "Cargando" : (BatteryService.onBattery ? "En batería" : "Conectado")
            active: BatteryService.charging
            accentWhenActive: BatteryService.percentage <= 15
            onToggled: {}
        }
        QuickToggle {
            width: (toggles.width - toggles.columnSpacing) / 2
            icon: "power_settings_new"
            title: "Sesión"
            subtitle: "Suspender / salir"
            active: false
            onToggled: Quickshell.execDetached(["wlogout"])
        }
        QuickToggle {
            width: (toggles.width - toggles.columnSpacing) / 2
            icon: "restart_alt"
            title: "Recargar"
            subtitle: "Hyprland + QS"
            active: false
            onToggled: {
                Quickshell.execDetached(["hyprctl", "reload"])
                Quickshell.reload(true)
            }
        }
        QuickToggle {
            width: (toggles.width - toggles.columnSpacing) / 2
            icon: "swap_horiz"
            title: "Kritteria normal"
            subtitle: "Cambiar de shell"
            active: false
            onToggled: Quickshell.execDetached(["bash", Quickshell.shellPath("scripts/switch-shell.sh")])
        }
    }

    IslandSlider {
        width: parent.width
        icon: AudioService.icon
        value: AudioService.volume
        from: 0
        to: 1
        onMoved: value => AudioService.setVolume(value)
    }

    WallpaperSection {
        width: parent.width
    }
}
