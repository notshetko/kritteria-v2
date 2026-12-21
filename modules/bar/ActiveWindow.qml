pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config

Item {
    id: root

    property bool vertical: false
    readonly property string appId: ToplevelManager.activeToplevel?.appId ?? ""
    readonly property string windowTitle: ToplevelManager.activeToplevel?.title ?? "Escritorio"
    readonly property string iconSource: root.appId !== "" ? Quickshell.iconPath(root.appId, "") : ""

    readonly property bool expanded: hover.hovered && !vertical

    implicitWidth: vertical ? 30 : (expanded ? 196 : 80)
    implicitHeight: 24
    visible: !vertical

    Behavior on implicitWidth { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

    HoverHandler { id: hover }

    Row {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        spacing: 6

        Image {
            id: titleIcon
            width: 14
            height: 14
            anchors.verticalCenter: parent.verticalCenter
            source: root.iconSource
            visible: root.iconSource !== ""
            fillMode: Image.PreserveAspectFit
            smooth: true
        }

        Text {
            width: parent.width - (titleIcon.visible ? titleIcon.width + parent.spacing : 0)
            anchors.verticalCenter: parent.verticalCenter
            text: root.windowTitle
            color: Theme.textPrimary
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 11
            font.weight: Font.Medium
            elide: Text.ElideRight
        }
    }
}
