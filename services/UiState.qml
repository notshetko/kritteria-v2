pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

// Estado compartido de overlays (tray, ajustes, selector de imágenes).
// Mantiene una sola capa modal abierta a la vez.
Singleton {
    id: root

    property bool trayOpen: false
    property bool settingsOpen: false
    property string settingsTab: "system"
    property bool imagePickerOpen: false
    property string imageTargetId: ""

    readonly property bool modalOpen: trayOpen || settingsOpen || imagePickerOpen

    function closeOverlays() {
        root.trayOpen = false
        root.settingsOpen = false
        root.imagePickerOpen = false
    }

    function openTray() {
        root.closeOverlays()
        root.trayOpen = true
    }

    function closeTray() {
        root.trayOpen = false
    }

    function toggleTray() {
        if (root.trayOpen)
            root.closeTray()
        else
            root.openTray()
    }

    function openSettings(tab) {
        const next = (tab && String(tab).length > 0) ? String(tab) : root.settingsTab
        root.closeOverlays()
        root.settingsTab = next
        root.settingsOpen = true
    }

    function closeSettings() {
        root.settingsOpen = false
    }

    function toggleSettings() {
        if (root.settingsOpen)
            root.closeSettings()
        else
            root.openSettings()
    }

    function openImagePicker(widgetId) {
        root.closeOverlays()
        root.imageTargetId = widgetId || ""
        root.imagePickerOpen = true
    }

    function closeImagePicker() {
        root.imagePickerOpen = false
        root.imageTargetId = ""
    }
}
