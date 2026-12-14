pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.config
import qs.modules.bar

PanelWindow {
    id: root

    required property var monitor

    readonly property string edge: Config.options.bar.edge
    readonly property bool vertical: edge === "left" || edge === "right"
    readonly property int thickness: Config.options.bar.thickness
    readonly property bool floating: Config.options.bar.floating
    readonly property bool fullscreenOnMonitor: {
        if (!Config.options.bar.hideOnFullscreen || !monitor)
            return false
        return Hyprland.workspaces.values.some(ws => ws.monitor?.name === monitor.name && ws.active && ws.hasFullscreen)
    }

    screen: monitor
    visible: Config.ready && !fullscreenOnMonitor
    color: "transparent"

    WlrLayershell.namespace: "quickshell:bar"
    WlrLayershell.layer: WlrLayer.Top
    exclusionMode: ExclusionMode.Ignore
    exclusiveZone: (!fullscreenOnMonitor && Config.options.bar.reserveSpace)
        ? (thickness + (floating ? 8 : 0))
        : 0

    anchors {
        top: edge === "top" || vertical
        bottom: edge === "bottom" || vertical
        left: edge === "left" || !vertical
        right: edge === "right" || !vertical
    }

    // Espacio extra transparente para que DynamicIsland pueda expandirse sin redimensionar la superficie Wayland.
    // La máscara limita los clics exactamente a la barra y al tamaño actual de la isla.
    implicitHeight: vertical ? (monitor ? monitor.height : 1080) : 440
    implicitWidth: vertical ? 440 : (monitor ? monitor.width : 1920)

    mask: Region {
        item: root.floating ? leftPill : barStrip
        Region { item: centerSlot }
        Region { item: root.floating ? rightPill : null }
    }

    Item {
        id: barStrip

        anchors {
            top: root.edge === "bottom" ? undefined : parent.top
            bottom: root.edge === "top" ? undefined : parent.bottom
            left: root.edge === "right" ? undefined : parent.left
            right: root.edge === "left" ? undefined : parent.right
        }
        width: root.vertical ? root.thickness : parent.width
        height: root.vertical ? parent.height : root.thickness

        Rectangle {
            anchors.fill: parent
            visible: !root.floating
            color: Theme.barBackground
            Behavior on color { ColorAnimation { duration: 220 } }

            Rectangle {
                anchors {
                    top: root.edge === "bottom" ? parent.top : undefined
                    bottom: root.edge === "top" ? parent.bottom : undefined
                    left: root.edge === "right" ? parent.left : (root.vertical ? undefined : parent.left)
                    right: root.edge === "left" ? parent.right : (root.vertical ? undefined : parent.right)
                }
                width: root.vertical ? 1 : parent.width
                height: root.vertical ? parent.height : 1
                color: Theme.barBorder
                Behavior on color { ColorAnimation { duration: 220 } }
            }
        }

        // Izquierda / Arriba
        Rectangle {
            id: leftPill
            anchors {
                left: root.vertical ? undefined : parent.left
                leftMargin: root.vertical ? 0 : 12
                top: root.vertical ? parent.top : undefined
                topMargin: root.vertical ? 12 : 0
                verticalCenter: root.vertical ? undefined : parent.verticalCenter
                horizontalCenter: root.vertical ? parent.horizontalCenter : undefined
            }
            visible: Config.options.bar.leftModules.length > 0
            width: root.vertical ? 40 : leftFlow.implicitWidth + 24
            height: root.vertical ? leftFlow.implicitHeight + 24 : 40
            radius: Config.options.appearance.cornerRadius
            color: Theme.pillBackground
            border.width: 1
            border.color: Theme.pillBorder
            Behavior on color { ColorAnimation { duration: 220 } }

            Grid {
                id: leftFlow
                anchors.centerIn: parent
                columns: root.vertical ? 1 : Math.max(1, Config.options.bar.leftModules.length)
                spacing: 10
                verticalItemAlignment: Grid.AlignVCenter
                horizontalItemAlignment: Grid.AlignHCenter

                Repeater {
                    model: Config.options.bar.leftModules
                    delegate: BarModuleSlot {
                        required property string modelData
                        moduleId: modelData
                        vertical: root.vertical
                    }
                }
            }
        }

        // Derecha / Abajo
        Rectangle {
            id: rightPill
            anchors {
                right: root.vertical ? undefined : parent.right
                rightMargin: root.vertical ? 0 : 12
                bottom: root.vertical ? parent.bottom : undefined
                bottomMargin: root.vertical ? 12 : 0
                verticalCenter: root.vertical ? undefined : parent.verticalCenter
                horizontalCenter: root.vertical ? parent.horizontalCenter : undefined
            }
            visible: Config.options.bar.rightModules.length > 0
            width: root.vertical ? 40 : rightFlow.implicitWidth + 20
            height: root.vertical ? rightFlow.implicitHeight + 20 : 40
            radius: Config.options.appearance.cornerRadius
            color: Theme.pillBackground
            border.width: 1
            border.color: Theme.pillBorder
            Behavior on color { ColorAnimation { duration: 220 } }

            Grid {
                id: rightFlow
                anchors.centerIn: parent
                columns: root.vertical ? 1 : Math.max(1, Config.options.bar.rightModules.length)
                spacing: 6
                verticalItemAlignment: Grid.AlignVCenter
                horizontalItemAlignment: Grid.AlignHCenter

                Repeater {
                    model: Config.options.bar.rightModules
                    delegate: BarModuleSlot {
                        required property string modelData
                        moduleId: modelData
                        vertical: root.vertical
                    }
                }
            }
        }
    }

    // Centro (Dynamic Island u otros módulos centrales con libertad de expansión)
    Item {
        id: centerSlot
        anchors {
            horizontalCenter: root.vertical ? undefined : parent.horizontalCenter
            verticalCenter: root.vertical ? parent.verticalCenter : undefined
            top: root.edge === "top" ? parent.top : undefined
            topMargin: root.edge === "top" ? 4 : 0
            bottom: root.edge === "bottom" ? parent.bottom : undefined
            bottomMargin: root.edge === "bottom" ? 4 : 0
            left: root.edge === "left" ? parent.left : undefined
            leftMargin: root.edge === "left" ? 4 : 0
            right: root.edge === "right" ? parent.right : undefined
            rightMargin: root.edge === "right" ? 4 : 0
        }
        width: centerFlow.implicitWidth
        height: centerFlow.implicitHeight

        Grid {
            id: centerFlow
            columns: root.vertical ? 1 : Math.max(1, Config.options.bar.centerModules.length)
            spacing: 8
            verticalItemAlignment: Grid.AlignVCenter
            horizontalItemAlignment: Grid.AlignHCenter

            Repeater {
                model: Config.options.bar.centerModules
                delegate: BarModuleSlot {
                    required property string modelData
                    moduleId: modelData
                    vertical: root.vertical
                }
            }
        }
    }
}
