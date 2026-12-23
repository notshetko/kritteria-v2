pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.config
import qs.services

PanelWindow {
    id: win

    required property var monitor
    readonly property bool focusedMonitor: Hyprland.focusedMonitor?.name === monitor?.name

    screen: monitor
    visible: UiState.settingsOpen && focusedMonitor
    color: "transparent"

    WlrLayershell.namespace: "kritteria:settings"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    mask: Region {
        x: 0
        y: 0
        width: win.visible ? win.width : 0
        height: win.visible ? win.height : 0
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.scrimGlass
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        onClicked: UiState.closeSettings()
    }

    SettingsPanel {
        id: panel
        anchors.centerIn: parent
        width: Math.min(1080, parent.width - 96)
        height: Math.min(700, parent.height - 110)

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onWheel: wheel => wheel.accepted = true
            z: -1
        }
    }
}
