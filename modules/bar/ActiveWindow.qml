pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.config

// Pill de la aplicación activa: icono + appId + título + workspace.
Rectangle {
    id: root

    property bool vertical: false
    readonly property string appId: ToplevelManager.activeToplevel?.appId ?? ""
    readonly property string windowTitle: ToplevelManager.activeToplevel?.title ?? "Escritorio"
    readonly property string iconSource: root.appId !== "" ? Quickshell.iconPath(root.appId, "") : ""
    readonly property string workspaceName: {
        const ws = Hyprland.focusedWorkspace
        if (!ws)
            return "Escritorio"
        const name = String(ws.name ?? "")
        if (name.startsWith("special:")) {
            const key = name.substring(8)
            return key === "chat" ? "Chat" : key === "musica" ? "Música" : key
        }
        return "Espacio " + (ws.id ?? "")
    }
    readonly property bool expanded: hover.hovered && !root.vertical

    implicitWidth: root.vertical ? 30 : 198
    implicitHeight: 32
    width: implicitWidth
    height: implicitHeight
    visible: !root.vertical
    radius: 11
    color: root.appId !== "" && hover.hovered ? Theme.glassCardHover : "transparent"
    clip: true

    Behavior on color { ColorAnimation { duration: 140 } }
    HoverHandler { id: hover }

    Row {
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: parent.left
        anchors.leftMargin: 4
        anchors.right: parent.right
        anchors.rightMargin: 8
        spacing: 7

        Rectangle {
            width: 24
            height: 24
            radius: 8
            anchors.verticalCenter: parent.verticalCenter
            color: Theme.mintSoft

            Image {
                id: titleIcon
                anchors.centerIn: parent
                width: 15
                height: 15
                source: root.iconSource
                visible: root.iconSource !== ""
                fillMode: Image.PreserveAspectFit
                smooth: true
            }
            Text {
                anchors.centerIn: parent
                visible: root.iconSource === ""
                text: root.appId === "" ? "desktop_windows" : "apps"
                font.family: Config.options.appearance.iconFontFamily
                font.pixelSize: 15
                color: Theme.mint
            }
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 31
            spacing: 0

            Text {
                width: parent.width
                text: root.appId !== "" ? root.appId : root.workspaceName
                color: Theme.mint
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 8
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }
            Text {
                width: parent.width
                text: root.appId !== "" ? root.windowTitle : root.workspaceName
                color: Theme.glassText
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 11
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }
        }
    }
}
