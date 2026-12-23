pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.config
import qs.services
import qs.modules.bar.island

Column {
    id: root

    property string popup: ""
    property bool showMixer: false

    spacing: 11

    function toggleWifi() {
        const next = !NetworkService.wifiEnabled
        NetworkService.toggleWifi()
        if (!next && root.popup === "wifi")
            root.popup = ""
        ToastService.show(next ? "Wi-Fi activado" : "Wi-Fi desactivado", next ? "wifi" : "wifi_off")
    }

    function toggleBluetooth() {
        const next = !BluetoothService.enabled
        BluetoothService.togglePower()
        if (!next && root.popup === "bluetooth")
            root.popup = ""
        ToastService.show(next ? "Bluetooth activado" : "Bluetooth desactivado", "bluetooth")
    }

    function nextKeyboardLayout() {
        KeyboardService.nextLayout()
        ToastService.show("Distribución del teclado cambiada", "keyboard")
    }

    Grid {
        id: toggles
        width: parent.width
        columns: 2
        rowSpacing: 9
        columnSpacing: 9

        QuickToggle {
            width: (toggles.width - toggles.columnSpacing) / 2
            icon: NetworkService.icon
            title: "Wi-Fi"
            subtitle: !NetworkService.wifiEnabled ? "Desactivado"
                : NetworkService.connected ? NetworkService.networkName
                : "Sin conexión"
            active: NetworkService.wifiEnabled
            expandable: true
            expanded: root.popup === "wifi"
            onToggled: root.toggleWifi()
            onExpandRequested: root.popup = root.popup === "wifi" ? "" : "wifi"
        }
        QuickToggle {
            width: (toggles.width - toggles.columnSpacing) / 2
            icon: "bluetooth"
            title: "Bluetooth"
            subtitle: !BluetoothService.enabled ? "Desactivado"
                : BluetoothService.connected ? BluetoothService.deviceName
                : "Sin dispositivos"
            active: BluetoothService.enabled
            expandable: true
            expanded: root.popup === "bluetooth"
            onToggled: root.toggleBluetooth()
            onExpandRequested: root.popup = root.popup === "bluetooth" ? "" : "bluetooth"
        }
        QuickToggle {
            visible: BatteryService.present
            width: (toggles.width - toggles.columnSpacing) / 2
            icon: BatteryService.icon
            title: BatteryService.percentage + "%"
            subtitle: BatteryService.charging ? "Cargando" : (BatteryService.onBattery ? "En batería" : "Conectado")
            active: BatteryService.charging
            accentWhenActive: BatteryService.percentage <= 15
            onToggled: {}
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
            icon: "power_settings_new"
            title: "Sesión"
            subtitle: "Suspender / salir"
            active: false
            onToggled: Quickshell.execDetached(["wlogout"])
        }
        QuickToggle {
            width: (toggles.width - toggles.columnSpacing) / 2
            icon: "swap_horiz"
            title: "Kritteria normal"
            subtitle: "Cambiar de shell"
            active: false
            onToggled: Quickshell.execDetached(["bash", Quickshell.shellPath("scripts/switch-shell.sh")])
        }
        QuickToggle {
            width: (toggles.width - toggles.columnSpacing) / 2
            icon: "keyboard"
            title: "Teclado"
            subtitle: KeyboardService.layoutName || "Distribución"
            active: false
            onToggled: root.nextKeyboardLayout()
        }
        QuickToggle {
            width: (toggles.width - toggles.columnSpacing) / 2
            icon: "settings"
            title: "Ajustes"
            subtitle: "Sistema, shell y más"
            active: UiState.settingsOpen
            onToggled: UiState.openSettings()
        }
    }

    Loader {
        width: parent.width
        active: root.popup !== ""
        visible: active
        height: active && item ? item.implicitHeight : 0
        sourceComponent: root.popup === "wifi" ? wifiComp : bluetoothComp
    }

    Column {
        width: parent.width
        spacing: 7

        Row {
            width: parent.width
            spacing: 6
            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - mixerButton.width - 6
                text: "Volumen general"
                color: Theme.glassTextSecondary
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 10
                font.weight: Font.DemiBold
            }
            Rectangle {
                id: mixerButton
                width: mixerText.implicitWidth + 24
                height: 24
                radius: 9
                color: root.showMixer || mixerArea.containsMouse ? Theme.mintSoft : Theme.glassCard
                border.width: 1
                border.color: root.showMixer ? Theme.mint : Theme.glassBorder
                Text {
                    id: mixerText
                    anchors.centerIn: parent
                    text: (root.showMixer ? "expand_less " : "tune ") + "Mezclador"
                    font.family: Config.options.appearance.fontFamily
                    font.pixelSize: 9
                    font.weight: Font.DemiBold
                    color: Theme.mint
                }
                MouseArea {
                    id: mixerArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.showMixer = !root.showMixer
                }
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
    }

    Loader {
        width: parent.width
        active: root.showMixer
        visible: active
        height: active && item ? item.implicitHeight : 0
        sourceComponent: mixerComp
    }

    // Acceso directo a los ajustes completos (wallpaper vive allí, no en la isla).
    Rectangle {
        width: parent.width
        height: 38
        radius: 13
        color: settingsArea.containsMouse ? Theme.mint : Theme.glassCard
        border.width: 1
        border.color: settingsArea.containsMouse ? "transparent" : Theme.glassBorderStrong

        Behavior on color { ColorAnimation { duration: 130 } }

        Row {
            anchors.centerIn: parent
            spacing: 8
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "settings"
                font.family: Config.options.appearance.iconFontFamily
                font.pixelSize: 17
                color: settingsArea.containsMouse ? Theme.mintText : Theme.mint
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Abrir ajustes completos del shell"
                color: settingsArea.containsMouse ? Theme.mintText : Theme.glassText
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }
        }

        MouseArea {
            id: settingsArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: UiState.openSettings()
        }
    }

    Component { id: wifiComp; IslandNetworkPanel {} }
    Component { id: bluetoothComp; IslandBluetoothPanel {} }
    Component { id: mixerComp; IslandAppMixer {} }
}
