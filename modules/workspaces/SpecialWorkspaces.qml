pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Hyprland
import qs.config
import qs.services

// Accesos circulares a los workspaces especiales (Discord/Spotify en el mockup)
// con botón + para añadir y clic derecho para quitar espacios extra.
Row {
    id: root

    property bool vertical: false
    readonly property var nombres: Config.options.bar.specialWorkspaces || []
    property string activo: ""

    spacing: 5
    visible: !vertical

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

    function iconPathPara(nombre) {
        switch (nombre) {
            case "chat": return Quickshell.iconPath("discord", "")
            case "musica": return Quickshell.iconPath("spotify", "") || Quickshell.iconPath("spotify-launcher", "")
            default: return ""
        }
    }

    function labelPara(nombre) {
        switch (nombre) {
            case "chat": return "Chat"
            case "musica": return "Música"
            default: return nombre
        }
    }

    function addSpecial() {
        const current = (Config.options.bar.specialWorkspaces || []).slice()
        let n = 1
        while (current.indexOf("extra" + n) !== -1)
            n++
        if (current.length >= 6) {
            ToastService.show("Máximo de espacios especiales alcanzado", "info")
            return
        }
        current.push("extra" + n)
        Config.options.bar.specialWorkspaces = current
        ToastService.show("Espacio especial " + n + " añadido", "add_circle")
    }

    function removeSpecial() {
        const current = (Config.options.bar.specialWorkspaces || []).slice()
        if (current.length <= 1) {
            ToastService.show("Debe quedar al menos un espacio especial", "info")
            return
        }
        const removed = current.pop()
        Config.options.bar.specialWorkspaces = current
        ToastService.show("Espacio " + root.labelPara(removed) + " eliminado", "remove_circle")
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
            readonly property bool hovered: area.containsMouse
            readonly property string iconPath: root.iconPathPara(modelData)

            width: 32
            height: 32
            radius: 16
            color: boton.abierto ? Theme.mint
                : (boton.hovered ? Theme.glassCardHover : Theme.glassSoft)
            border.width: boton.abierto ? 2 : 1
            border.color: boton.abierto ? Theme.glassText : Theme.glassBorderStrong

            Behavior on color { ColorAnimation { duration: 140 } }

            Image {
                anchors.centerIn: parent
                width: 20
                height: 20
                visible: boton.iconPath !== ""
                source: boton.iconPath
                fillMode: Image.PreserveAspectFit
                smooth: true
            }
            Text {
                anchors.centerIn: parent
                visible: boton.iconPath === ""
                text: root.iconoPara(boton.modelData)
                font.family: Config.options.appearance.iconFontFamily
                font.pixelSize: 16
                color: boton.abierto ? Theme.mintText : (boton.existe ? Theme.mint : Theme.glassTextSecondary)
            }

            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: mouse => {
                    if (mouse.button === Qt.RightButton)
                        root.removeSpecial()
                    else
                        root.alternar(boton.modelData)
                }
                ToolTip.visible: area.containsMouse
                ToolTip.text: root.labelPara(boton.modelData) + " · clic derecho para quitar el último"
                ToolTip.delay: 500
            }
        }
    }

    Rectangle {
        id: addButton
        width: 26
        height: 26
        anchors.verticalCenter: parent.verticalCenter
        radius: 13
        color: addArea.containsMouse ? Theme.mint : Theme.glassSoft
        border.width: 1
        border.color: addArea.containsMouse ? "transparent" : Theme.glassBorderStrong

        Behavior on color { ColorAnimation { duration: 120 } }

        Text {
            anchors.centerIn: parent
            text: "add"
            font.family: Config.options.appearance.iconFontFamily
            font.pixelSize: 17
            color: addArea.containsMouse ? Theme.mintText : Theme.mint
        }

        MouseArea {
            id: addArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: mouse => {
                if (mouse.button === Qt.RightButton)
                    root.removeSpecial()
                else
                    root.addSpecial()
            }
            ToolTip.visible: addArea.containsMouse
            ToolTip.text: "Añadir espacio especial (clic derecho: quitar último)"
            ToolTip.delay: 450
        }
    }
}
