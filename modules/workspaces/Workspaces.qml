pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Hyprland
import qs.config
import qs.services

// Entrada al overview de espacios de trabajo (estilo pill del mockup).
Rectangle {
    id: root

    property bool vertical: false

    readonly property var focused: Hyprland.focusedWorkspace
    readonly property var activeId: Math.max(1, Math.min(100, focused?.id ?? 1))
    readonly property int total: Math.max(1, Config.options.bar.workspaceCount)
    readonly property bool hovered: area.containsMouse

    implicitWidth: root.vertical ? 28 : (content.implicitWidth + 18)
    implicitHeight: root.vertical ? 28 : 32
    width: implicitWidth
    height: implicitHeight
    radius: 12
    color: root.hovered ? Theme.glassCardHover : "transparent"
    border.width: 1
    border.color: root.hovered ? Theme.glassBorderStrong : "transparent"

    Behavior on color { ColorAnimation { duration: 140 } }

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

    Row {
        id: content
        anchors.centerIn: parent
        spacing: 6

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "dashboard"
            font.family: Config.options.appearance.iconFontFamily
            font.pixelSize: 17
            color: Theme.mint
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: !root.vertical
            text: "Espacios"
            color: Theme.glassText
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 11
            font.weight: Font.DemiBold
        }
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            visible: !root.vertical
            width: numberText.implicitWidth + 12
            height: 20
            radius: 8
            color: Theme.mintSoft
            Text {
                id: numberText
                anchors.centerIn: parent
                text: root.activeId + "/" + root.total
                color: Theme.mint
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 9
                font.weight: Font.Bold
            }
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton
        onClicked: OverviewState.toggle()
        onWheel: wheel => {
            if (wheel.angleDelta.y > 0)
                root.relativo(-1)
            else if (wheel.angleDelta.y < 0)
                root.relativo(1)
        }
    }
}
