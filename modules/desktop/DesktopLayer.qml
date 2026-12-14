pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services

PanelWindow {
    id: layer

    required property var monitor

    screen: monitor
    visible: (monitor === Quickshell.screens[0]) && DesktopWidgets.loaded
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore

    WlrLayershell.namespace: "kritteria:desktop"
    WlrLayershell.layer: DesktopWidgets.locked ? WlrLayer.Bottom : WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    // Bloqueado: región de entrada vacía -> clic atraviesa al escritorio.
    // Editando: región completa -> se puede arrastrar cualquier widget.
    mask: Region {
        x: 0
        y: 0
        width: DesktopWidgets.locked ? 0 : layer.width
        height: DesktopWidgets.locked ? 0 : layer.height
    }

    DesktopWidgetCanvas {
        anchors.fill: parent
    }
}
