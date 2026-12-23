pragma ComponentBehavior: Bound

import QtQuick
import qs.config
import qs.modules.bar.island

Rectangle {
    id: root

    property string icon: ""
    property string title: ""
    property string artUrl: ""
    signal activated()

    implicitWidth: Math.min(140, label.implicitWidth + (root.artUrl !== "" ? 40 : 34))
    implicitHeight: 26
    radius: height / 2
    color: area.containsMouse ? Theme.glassCardHover : Theme.glassCard
    border.width: 1
    border.color: Theme.glassBorder

    Behavior on color { ColorAnimation { duration: 140 } }

    Row {
        anchors.centerIn: parent
        spacing: 6

        IslandCover {
            visible: root.artUrl !== ""
            anchors.verticalCenter: parent.verticalCenter
            size: 20
            source: root.artUrl
        }

        Text {
            visible: root.artUrl === ""
            anchors.verticalCenter: parent.verticalCenter
            text: root.icon
            font.family: Config.options.appearance.iconFontFamily
            font.pixelSize: 13
            color: root.icon === "fiber_manual_record" ? Theme.dangerGlass : Theme.mint
        }

        Text {
            id: label
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, 92)
            text: root.title
            elide: Text.ElideRight
            color: Theme.glassText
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
