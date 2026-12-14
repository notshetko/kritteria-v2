pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Networking

Singleton {
    id: root

    readonly property bool available: Networking.devices.values.length > 0
    readonly property bool wifiEnabled: Networking.wifiEnabled
    readonly property var wifiDevice: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var networks: wifiDevice?.networks?.values ?? []
    readonly property var sortedNetworks: [...root.networks].sort((a, b) => {
        if (a.connected !== b.connected)
            return a.connected ? -1 : 1
        return (b.signalStrength ?? 0) - (a.signalStrength ?? 0)
    })
    readonly property var activeNetwork: root.networks.find(n => n.connected) ?? null
    readonly property bool connected: root.activeNetwork !== null
    readonly property string networkName: root.activeNetwork?.name ?? ""
    readonly property real strength: root.activeNetwork?.signalStrength ?? 0

    readonly property string icon: {
        if (!root.wifiEnabled)
            return "wifi_off"
        if (!root.connected)
            return "wifi_find"
        if (root.strength >= 0.75)
            return "signal_wifi_4_bar"
        if (root.strength >= 0.5)
            return "network_wifi_3_bar"
        if (root.strength >= 0.25)
            return "network_wifi_2_bar"
        return "network_wifi_1_bar"
    }

    function toggleWifi() {
        Networking.wifiEnabled = !Networking.wifiEnabled
    }

    function isSecure(network) {
        return (network?.security ?? WifiSecurityType.Open) !== WifiSecurityType.Open
            && (network?.security ?? WifiSecurityType.Unknown) !== WifiSecurityType.Unknown
    }

    function connect(network, psk) {
        if (!network)
            return
        if (psk && psk.length > 0)
            network.connectWithPsk(psk)
        else
            network.connect()
    }

    function disconnect(network) {
        network?.disconnect()
    }
}
