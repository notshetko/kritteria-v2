pragma ComponentBehavior: Bound

import QtQuick
import qs.config

Rectangle {
    id: root

    property string icono: ""
    property bool resaltado: false
    property bool peligro: false

    signal clic()

    width: 28
    height: 28
    radius: 14
    color: resaltado
        ? (peligro ? Theme.danger : Theme.accent)
        : (area.containsMouse ? Theme.hoverBackground : "transparent")

    Behavior on color { ColorAnimation { duration: 150 } }

    Text {
        anchors.centerIn: parent
        text: root.icono
        font.family: Config.options.appearance.iconFontFamily
        font.pixelSize: 18
        color: root.resaltado
            ? (root.peligro ? Theme.errorText : Theme.accentText)
            : Theme.textPrimary
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clic()
    }
}
