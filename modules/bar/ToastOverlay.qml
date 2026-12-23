pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.config
import qs.services

// Toast breve tras cada cambio correcto de configuración/estado.
PanelWindow {
    id: win

    required property var monitor

    readonly property bool focusedMonitor: Hyprland.focusedMonitor?.name === monitor?.name

    screen: monitor
    visible: ToastService.visible && focusedMonitor
    color: "transparent"
    anchors.top: true
    margins.top: 52
    implicitWidth: toastCard.width
    implicitHeight: toastCard.height

    WlrLayershell.namespace: "kritteria:toast"
    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Ignore
    mask: Region { item: toastCard }

    Rectangle {
        id: toastCard
        width: toastRow.implicitWidth + 34
        height: 38
        radius: 19
        color: Theme.glass
        border.width: 1
        border.color: Theme.glassBorderStrong
        opacity: ToastService.visible ? 1 : 0
        scale: ToastService.visible ? 1 : 0.94

        Behavior on opacity { NumberAnimation { duration: 150 } }
        Behavior on scale { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

        Row {
            id: toastRow
            anchors.centerIn: parent
            spacing: 8

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 24
                height: 24
                radius: 12
                color: Theme.mint
                Text {
                    anchors.centerIn: parent
                    text: ToastService.icon
                    font.family: Config.options.appearance.iconFontFamily
                    font.pixelSize: 15
                    color: Theme.mintText
                }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: ToastService.message
                color: Theme.glassText
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }
        }
    }
}
