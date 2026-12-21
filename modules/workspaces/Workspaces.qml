pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Hyprland
import qs.config

Grid {
    id: root

    property bool vertical: false
    property int cantidad: Config.options.bar.workspaceCount

    columns: vertical ? 1 : cantidad
    spacing: 5
    verticalItemAlignment: Grid.AlignVCenter
    horizontalItemAlignment: Grid.AlignHCenter

    function irA(numero) {
        Hyprland.dispatch(Hyprland.usingLua
            ? `hl.dsp.focus({ workspace = ${numero} })`
            : `workspace ${numero}`)
    }

    function relativo(delta) {
        Hyprland.dispatch(Hyprland.usingLua
            ? `hl.dsp.focus({ workspace = "r${delta > 0 ? "+1" : "-1"}" })`
            : `workspace e${delta > 0 ? "+1" : "-1"}`)
    }

    WheelHandler {
        onWheel: event => {
            if (event.angleDelta.y > 0)
                root.relativo(-1)
            else if (event.angleDelta.y < 0)
                root.relativo(1)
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
            readonly property bool hovered: area.containsMouse

            width: root.vertical ? 6 : (dot.activo ? 20 : 6)
            height: root.vertical ? (dot.activo ? 20 : 6) : 6
            radius: Math.min(width, height) / 2
            color: dot.activo
                ? Theme.accent
                : dot.hovered
                    ? Theme.textSecondary
                    : dot.ocupado
                        ? Qt.rgba(Theme.surfaceVariantText.r, Theme.surfaceVariantText.g, Theme.surfaceVariantText.b, 0.45)
                        : Qt.rgba(Theme.surfaceVariantText.r, Theme.surfaceVariantText.g, Theme.surfaceVariantText.b, 0.18)

            Behavior on width { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
            Behavior on height { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
            Behavior on color { ColorAnimation { duration: 140 } }

            MouseArea {
                id: area
                anchors.fill: parent
                anchors.margins: -4
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.irA(dot.numero)
            }
        }
    }
}
