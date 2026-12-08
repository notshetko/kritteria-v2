import Quickshell.Hyprland
import QtQuick

Row {
    id: root
    spacing: 4

    // Los nombres de tus workspaces especiales (los mismos que usas en Hyprland)
    property var nombres: ["chat", "musica"]

    // Cuál está abierto ahora mismo ("" si ninguno)
    property string activo: ""

    function alternar(nombre) {
        const comando = Hyprland.usingLua
            ? `hl.dsp.workspace.toggle_special('${nombre}')`
            : `togglespecialworkspace ${nombre}`
        Hyprland.dispatch(comando)
    }

    // Hyprland avisa con un evento cada vez que se abre o cierra uno especial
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

            property bool abierto: root.activo === modelData
            property bool existe: Hyprland.workspaces.values.some(w => w.name === "special:" + modelData)

            anchors.verticalCenter: parent.verticalCenter
            width: 24
            height: 24
            radius: 12
            color: abierto ? "#cba6f7" : "transparent"

            Behavior on color {
                ColorAnimation { duration: 150 }
            }

            Text {
                anchors.centerIn: parent
                text: modelData === "chat" ? "forum" : modelData === "musica" ? "music_note" : "widgets"
                font.family: "Material Symbols Rounded"
                font.pixelSize: 16
                color: boton.abierto ? "#1e1e2e" : "white"
                opacity: boton.abierto || boton.existe ? 1 : 0.5
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root.alternar(boton.modelData)
            }
        }
    }
}
