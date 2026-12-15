pragma ComponentBehavior: Bound

import QtQuick
import qs.config
import qs.services

Rectangle {
    id: root

    implicitWidth: Math.max(30, texto.implicitWidth + 16)
    implicitHeight: 26
    radius: Theme.radiusXs
    color: area.containsMouse ? Theme.hoverBackground : "transparent"

    Behavior on color { ColorAnimation { duration: 140 } }

    Text {
        id: texto
        anchors.centerIn: parent
        text: KeyboardService.layoutCode || "--"
        color: area.containsMouse ? Theme.textPrimary : Theme.textSecondary
        font.family: Config.options.appearance.fontFamily
        font.pixelSize: 10
        font.weight: Font.Medium
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: KeyboardService.nextLayout()
    }
}
