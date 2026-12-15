pragma ComponentBehavior: Bound

import QtQuick
import qs.config

Rectangle {
    id: root

    property string icon: ""
    property string title: ""
    signal activated()

    implicitWidth: Math.min(140, label.implicitWidth + 34)
    implicitHeight: 26
    radius: height / 2
    color: area.containsMouse ? Theme.hoverBackground : Theme.controlBackground

    Behavior on color { ColorAnimation { duration: 140 } }

    Row {
        anchors.centerIn: parent
        spacing: 6

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.icon
            font.family: Config.options.appearance.iconFontFamily
            font.pixelSize: 13
            color: root.icon === "fiber_manual_record" ? Theme.danger : Theme.accent
        }

        Text {
            id: label
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, 92)
            text: root.title
            elide: Text.ElideRight
            color: Theme.textPrimary
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 10
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.activated()
    }
}
