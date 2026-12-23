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

    // Widgets de imagen clicables en modo normal (abren el gestor de imágenes).
    readonly property var imageWidgets: DesktopWidgets.widgets.filter(w => w && w.type === "imageWidget")

    function hitX(i) {
        return DesktopWidgets.locked && layer.imageWidgets[i] ? Math.round(layer.imageWidgets[i].x) : 0
    }
    function hitY(i) {
        return DesktopWidgets.locked && layer.imageWidgets[i] ? Math.round(layer.imageWidgets[i].y) : 0
    }
    function hitW(i) {
        return DesktopWidgets.locked && layer.imageWidgets[i] ? Math.round(layer.imageWidgets[i].w) : 0
    }
    function hitH(i) {
        return DesktopWidgets.locked && layer.imageWidgets[i] ? Math.round(layer.imageWidgets[i].h) : 0
    }

    // Bloqueado: solo los widgets de imagen reciben clics (el resto atraviesa al escritorio).
    // Editando: región completa -> se puede arrastrar cualquier widget.
    mask: Region {
        x: 0
        y: 0
        width: DesktopWidgets.locked ? 0 : layer.width
        height: DesktopWidgets.locked ? 0 : layer.height

        Region { x: layer.hitX(0); y: layer.hitY(0); width: layer.hitW(0); height: layer.hitH(0) }
        Region { x: layer.hitX(1); y: layer.hitY(1); width: layer.hitW(1); height: layer.hitH(1) }
        Region { x: layer.hitX(2); y: layer.hitY(2); width: layer.hitW(2); height: layer.hitH(2) }
        Region { x: layer.hitX(3); y: layer.hitY(3); width: layer.hitW(3); height: layer.hitH(3) }
        Region { x: layer.hitX(4); y: layer.hitY(4); width: layer.hitW(4); height: layer.hitH(4) }
        Region { x: layer.hitX(5); y: layer.hitY(5); width: layer.hitW(5); height: layer.hitH(5) }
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

    Rectangle {
        visible: !DesktopWidgets.locked
        z: 10
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottomMargin: layer.barEdgeBottom + 18
        width: hintRow.implicitWidth + 26
        height: 34
        radius: 17
        color: Theme.glass
        border.width: 1
        border.color: Theme.glassBorderStrong

        Row {
            id: hintRow
            anchors.centerIn: parent
            spacing: 6

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 22
                height: 22
                radius: 8
                color: Theme.mintSoft
                Text {
                    anchors.centerIn: parent
                    text: "open_with"
                    font.family: Config.options.appearance.iconFontFamily
                    font.pixelSize: 13
                    color: Theme.mint
                }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Modo edición · arrastra los widgets · clic derecho para cambiar el modo"
                color: Theme.glassTextSecondary
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 10
                font.weight: Font.Medium
            }
        }
    }
}
