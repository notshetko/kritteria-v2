pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Bluetooth

Singleton {
    id: root

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool available: Bluetooth.adapters.values.length > 0
    readonly property bool enabled: root.adapter?.enabled ?? false
    readonly property var devices: Bluetooth.devices.values
    readonly property var connectedDevices: root.devices.filter(d => d.connected)
    readonly property bool connected: root.connectedDevices.length > 0
    readonly property string deviceName: root.connectedDevices[0]?.name ?? ""
    readonly property bool discovering: root.adapter?.discovering ?? false

    function togglePower() {
        if (root.adapter)
            root.adapter.enabled = !root.adapter.enabled
    }

    function toggleScan() {
        if (root.adapter)
            root.adapter.discovering = !root.adapter.discovering
    }

    function toggleDevice(device) {
        if (!device)
            return
        if (device.connected)
            device.disconnect()
        else if (device.paired)
            device.connect()
        else
            device.pair()
    }
}
