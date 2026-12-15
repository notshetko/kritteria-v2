pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Hyprland
import qs.config

Grid {
    id: root

    property bool vertical: false
    property var nombres: Config.options.bar.specialWorkspaces
    property string activo: ""

    columns: vertical ? 1 : Math.max(1, nombres.length)
    spacing: 2
    verticalItemAlignment: Grid.AlignVCenter
    horizontalItemAlignment: Grid.AlignHCenter

    function alternar(nombre) {
        const comando = Hyprland.usingLua
            ? `hl.dsp.workspace.toggle_special('${nombre}')`
            : `togglespecialworkspace ${nombre}`
        Hyprland.dispatch(comando)
    }

    function iconoPara(nombre) {
        switch (nombre) {
            case "chat": return "forum"
            case "musica": return "music_note"
            default: return "widgets"
        }
    }

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "activespecial") {
                const nombre = event.data.split(",")[0]
                root.activo = nombre.replace("special:", "")
            }
        }
    }

    Repeater {
        model: root.nombres

        Rectangle {
            id: boton
            required property string modelData

            readonly property bool abierto: root.activo === modelData
            readonly property bool existe: Hyprland.workspaces.values.some(w => w.name === "special:" + modelData)

            width: 26
            height: 26
            radius: Theme.radiusXs
            color: boton.abierto
                ? Theme.accentSoft
                : area.containsMouse ? Theme.hoverBackground : "transparent"

            Behavior on color { ColorAnimation { duration: 140 } }

            Text {
                anchors.centerIn: parent
                text: root.iconoPara(boton.modelData)
                font.family: Config.options.appearance.iconFontFamily
                font.pixelSize: 16
                color: boton.abierto ? Theme.accent : Theme.textSecondary
                opacity: boton.abierto || boton.existe ? 1 : 0.4
            }

            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.alternar(boton.modelData)
            }
        }
    }
}
