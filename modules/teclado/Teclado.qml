pragma ComponentBehavior: Bound

import QtQuick
import qs.config
import qs.services

Rectangle {
    id: root

    implicitWidth: Math.max(28, texto.implicitWidth + 14)
    implicitHeight: 28
    radius: 14
    color: area.containsMouse ? Theme.hoverBackground : "transparent"

    Behavior on color { ColorAnimation { duration: 150 } }

    Text {
        id: texto
        anchors.centerIn: parent
        text: KeyboardService.layoutCode || "--"
        color: Theme.textPrimary
        font.family: Config.options.appearance.fontFamily
        font.pixelSize: 12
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
