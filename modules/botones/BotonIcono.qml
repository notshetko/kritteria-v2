pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import qs.config

Rectangle {
    id: root

    property string icono: ""
    property string tooltip: ""
    property bool resaltado: false
    property bool peligro: false

    signal clic()

    width: 26
    height: 26
    radius: 8
    color: resaltado
        ? (peligro ? Qt.rgba(Theme.danger.r, Theme.danger.g, Theme.danger.b, 0.20) : Theme.mintSoft)
        : (area.containsMouse ? Theme.glassCardHover : "transparent")

    Behavior on color { ColorAnimation { duration: 140 } }

    Text {
        anchors.centerIn: parent
        text: root.icono
        font.family: Config.options.appearance.iconFontFamily
        font.pixelSize: 17
        color: root.resaltado
            ? (root.peligro ? Theme.dangerGlass : Theme.mint)
            : (area.containsMouse ? Theme.glassText : Theme.glassTextSecondary)
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clic()
    }

    ToolTip.visible: root.tooltip !== "" && area.containsMouse
    ToolTip.text: root.tooltip
    ToolTip.delay: 400
}
