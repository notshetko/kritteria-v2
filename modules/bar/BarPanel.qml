import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick
import qs.modules.bar
import qs.modules.botones
import qs.modules.teclado
import qs.modules.workspaces

PanelWindow {
    id: root

    required property var monitor
    required property var settings
    readonly property bool vertical: settings.edge === "left" || settings.edge === "right"
    readonly property bool fullscreenOnMonitor: {
        if (!settings.hideOnFullscreen || !monitor)
            return false
        return Hyprland.workspaces.values.some(ws => ws.monitor?.name === monitor.name && ws.hasFullscreen)
    }

    screen: monitor
    visible: !fullscreenOnMonitor
    color: "transparent"
    implicitWidth: vertical ? settings.thickness : 0
    implicitHeight: vertical ? 0 : settings.thickness
    exclusiveZone: settings.reserveSpace ? settings.thickness : 0
    exclusionMode: settings.reserveSpace ? ExclusionMode.Normal : ExclusionMode.Ignore
    WlrLayershell.namespace: "kritteria:bar"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    anchors {
        top: settings.edge === "top" || vertical
        bottom: settings.edge === "bottom" || vertical
        left: settings.edge === "left" || !vertical
        right: settings.edge === "right" || !vertical
    }

    // Rotating the layout keeps modules in their natural horizontal orientation
    // while allowing the panel itself to dock on either vertical edge.
    Item {
        id: layoutViewport
        anchors.centerIn: parent
        width: root.vertical ? parent.height : parent.width
        height: root.vertical ? parent.width : parent.height
        rotation: root.vertical ? 90 : 0

        Item {
            anchors.fill: parent

            Rectangle {
                anchors.fill: parent
                color: "#11111b"
                opacity: 0.94
            }

            Rectangle {
                id: leftGroup
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                width: leftRow.implicitWidth + 28
                height: 40
                radius: 20
                color: "#1e1e2e"

                Row {
                    id: leftRow
                    anchors.left: parent.left
                    anchors.leftMargin: 14
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 12

                    Workspaces { anchors.verticalCenter: parent.verticalCenter }
                    SpecialWorkspaces { anchors.verticalCenter: parent.verticalCenter }

                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 210
                        Text {
                            width: parent.width
                            text: ToplevelManager.activeToplevel?.appId ?? ""
                            color: "#a6adc8"
                            font.pixelSize: 10
                            elide: Text.ElideRight
                        }
                        Text {
                            width: parent.width
                            text: ToplevelManager.activeToplevel?.title ?? "Escritorio"
                            color: "white"
                            font.pixelSize: 13
                            elide: Text.ElideRight
                        }
                    }
                }
            }

            DynamicIsland {
                anchors.centerIn: parent
            }

            Rectangle {
                anchors.right: parent.right
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                width: rightRow.implicitWidth + 24
                height: 40
                radius: 20
                color: "#1e1e2e"

                Row {
                    id: rightRow
                    anchors.centerIn: parent
                    spacing: 8
                    Teclado { anchors.verticalCenter: parent.verticalCenter }
                    BotonesUtilidad { anchors.verticalCenter: parent.verticalCenter }
                }
            }
        }
    }
}
