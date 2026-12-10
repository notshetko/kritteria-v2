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
    // Keep the content lane at the configured thickness; the island can grow
    // down into the extra transparent surface without moving the bar modules.
    implicitHeight: vertical ? 0 : settings.thickness + (island.expanded ? 112 : island.glanceVisible ? 36 : 0)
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

    Item {
        id: layoutViewport
        anchors.top: parent.top
        width: root.vertical ? parent.height : parent.width
        height: root.vertical ? parent.width : settings.thickness
        anchors.horizontalCenter: root.vertical ? undefined : parent.horizontalCenter
        anchors.verticalCenter: root.vertical ? parent.verticalCenter : undefined
        rotation: root.vertical ? 90 : 0

        Item {
            anchors.fill: parent

            Rectangle {
                anchors.fill: parent
                color: "#101018"
                opacity: 0.94
            }
            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 1
                color: "#30303d"
                opacity: 0.75
            }

            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                width: leftRow.implicitWidth + 28
                height: 40
                radius: 20
                color: "#1c1c28"
                border.width: 1
                border.color: "#292936"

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
                        spacing: 1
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
                            color: "#f2f2f7"
                            font.pixelSize: 12
                            elide: Text.ElideRight
                        }
                    }
                }
            }

            DynamicIsland {
                id: island
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                anchors.topMargin: 4
            }

            Rectangle {
                anchors.right: parent.right
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                width: rightRow.implicitWidth + 20
                height: 40
                radius: 20
                color: "#1c1c28"
                border.width: 1
                border.color: "#292936"

                Row {
                    id: rightRow
                    anchors.centerIn: parent
                    spacing: 5
                    Teclado { anchors.verticalCenter: parent.verticalCenter }
                    Rectangle { width: 1; height: 20; anchors.verticalCenter: parent.verticalCenter; color: "#454554" }
                    BotonesUtilidad { anchors.verticalCenter: parent.verticalCenter }
                    Rectangle { width: 1; height: 20; anchors.verticalCenter: parent.verticalCenter; color: "#454554" }
                    SystemButtons { anchors.verticalCenter: parent.verticalCenter }
                }
            }
        }
    }
}
