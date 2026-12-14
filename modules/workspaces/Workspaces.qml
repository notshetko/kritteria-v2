pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Hyprland
import qs.config

Grid {
    id: root

    property bool vertical: false
    property int cantidad: Config.options.bar.workspaceCount

    columns: vertical ? 1 : cantidad
    spacing: 6
    verticalItemAlignment: Grid.AlignVCenter
    horizontalItemAlignment: Grid.AlignHCenter

    WheelHandler {
        onWheel: event => {
            if (event.angleDelta.y > 0)
                Hyprland.dispatch("workspace e-1")
            else if (event.angleDelta.y < 0)
                Hyprland.dispatch("workspace e+1")
        }
    }

    Repeater {
        model: root.cantidad

        Rectangle {
            id: dot
            required property int index
            readonly property int numero: index + 1
            readonly property bool activo: Hyprland.focusedWorkspace?.id === numero
            readonly property bool ocupado: Hyprland.workspaces.values.some(w => w.id === numero)

            width: root.vertical ? 10 : (dot.activo ? 28 : 10)
            height: root.vertical ? (dot.activo ? 28 : 10) : 10
            radius: 5
            color: dot.activo ? Theme.accent : (dot.ocupado ? Theme.textSecondary : Theme.surfaceContainerHighest)

            Behavior on width { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
            Behavior on height { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
            Behavior on color { ColorAnimation { duration: 150 } }

            MouseArea {
                anchors.fill: parent
                anchors.margins: -3
                cursorShape: Qt.PointingHandCursor
                onClicked: Hyprland.dispatch("workspace " + dot.numero)
            }
        }
    }
}
