import Quickshell
import Quickshell.Hyprland
import QtQuick
import qs.modules.bar
import qs.modules.botones
import qs.modules.teclado
import qs.modules.workspaces

FloatingWindow {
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
    title: "Kritteria v2 — debug bar"
    color: "transparent"
    flags: Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.Tool
    x: monitor ? monitor.geometry.x : 0
    y: monitor ? monitor.geometry.y : 0
    width: monitor ? monitor.geometry.width : 1280
    height: monitor ? monitor.geometry.height : 720

    // The top-level window covers the monitor during debugging, but the bar
    // content remains a compact strip at the configured edge.
    Item {
        id: viewport
        anchors.fill: parent

        readonly property real barThickness: root.settings.thickness
        readonly property real contentWidth: root.vertical ? parent.height : parent.width
        readonly property real contentHeight: root.settings.thickness

        Item {
            id: barLayout
            width: viewport.contentWidth
            height: viewport.contentHeight
            rotation: root.vertical ? 90 : 0
            x: {
                if (!root.vertical) return 0
                const rotatedWidth = height
                return root.settings.edge === "left"
                    ? (rotatedWidth - width) / 2
                    : viewport.width - (rotatedWidth + width) / 2
            }
            y: {
                if (root.vertical) return (viewport.height - height) / 2
                return root.settings.edge === "bottom" ? viewport.height - height : 0
            }
            transformOrigin: Item.Center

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
