pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Wayland
import qs.config

Item {
    id: root

    property bool vertical: false
    readonly property string appId: ToplevelManager.activeToplevel?.appId ?? ""
    readonly property string windowTitle: ToplevelManager.activeToplevel?.title ?? "Escritorio"

    implicitWidth: vertical ? 32 : 200
    implicitHeight: vertical ? 32 : titleColumn.implicitHeight
    visible: !vertical

    Column {
        id: titleColumn
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        spacing: 1

        Text {
            width: parent.width
            visible: root.appId !== ""
            text: root.appId
            color: Theme.textSecondary
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 10
            elide: Text.ElideRight
        }

        Text {
            width: parent.width
            text: root.windowTitle
            color: Theme.textPrimary
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 12
            font.weight: Font.Medium
            elide: Text.ElideRight
        }
    }
}
