pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services

PanelWindow {
    id: layer

    required property var monitor

    readonly property int barEdgeTop: Config.options.bar.edge === "top" ? Config.options.bar.thickness : 0
    readonly property int barEdgeBottom: Config.options.bar.edge === "bottom" ? Config.options.bar.thickness : 0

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

    DesktopEditToolbar {
        visible: !DesktopWidgets.locked
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.topMargin: layer.barEdgeTop + 18
    }

    Text {
        visible: !DesktopWidgets.locked
        z: 10
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottomMargin: layer.barEdgeBottom + 18
        text: "Arrastra para mover · clic derecho para opciones"
        color: Theme.textSecondary
        font.family: Config.options.appearance.fontFamily
        font.pixelSize: 11
    }
}
