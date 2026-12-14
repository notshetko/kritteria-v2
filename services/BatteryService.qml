pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.UPower

Singleton {
    id: root

    readonly property var device: UPower.displayDevice
    readonly property bool present: root.device?.isPresent ?? false
    readonly property int percentage: Math.round(root.device?.percentage ?? 0)
    readonly property bool charging: root.device?.state === UPowerDeviceState.Charging
        || root.device?.state === UPowerDeviceState.PendingCharge
        || root.device?.state === UPowerDeviceState.FullyCharged
    readonly property bool onBattery: UPower.onBattery

    readonly property string icon: {
        if (!root.present)
            return "battery_unknown"
        if (root.charging)
            return "battery_charging_full"
        if (root.percentage >= 90)
            return "battery_full"
        if (root.percentage >= 70)
            return "battery_6_bar"
        if (root.percentage >= 50)
            return "battery_4_bar"
        if (root.percentage >= 30)
            return "battery_3_bar"
        if (root.percentage >= 15)
            return "battery_2_bar"
        return "battery_0_bar"
    }
}
