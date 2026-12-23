pragma ComponentBehavior: Bound

import QtQuick
import qs.config

Rectangle {
    id: root

    property string icon: "notifications"
    property string title: ""
    property string body: ""
    property string timeLabel: ""
    property color accentColor: Theme.mint

    signal closeRequested()

    implicitHeight: content.implicitHeight + 20
    radius: 14
    color: hoverHandler.hovered || closeArea.containsMouse ? Theme.glassCardHover : Theme.glassCard
    border.width: 1
    border.color: Theme.glassBorder

    HoverHandler { id: hoverHandler }

    Behavior on color { ColorAnimation { duration: 120 } }

    Column {
        id: content
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        spacing: 3

        Row {
            width: parent.width
            spacing: 8

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.icon || "notifications"
                font.family: Config.options.appearance.iconFontFamily
                font.pixelSize: 16
                color: root.accentColor
            }
            Text {
                width: parent.width - 24 - (timeText.visible ? timeText.width + 8 : 0)
                anchors.verticalCenter: parent.verticalCenter
                text: root.title
                color: Theme.glassText
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 11
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }
            Text {
                id: timeText
                visible: root.timeLabel !== ""
                anchors.verticalCenter: parent.verticalCenter
                text: root.timeLabel
                color: Theme.glassTextMuted
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 9
            }
        }

        Text {
            width: parent.width
            visible: root.body !== ""
            text: root.body
            color: Theme.glassTextSecondary
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 10
            elide: Text.ElideRight
            maximumLineCount: 1
        }
    }

    Rectangle {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 6
        width: 24
        height: 24
        radius: 8
        color: closeArea.containsMouse ? Theme.glassCardHover : "transparent"
        opacity: hoverHandler.hovered || closeArea.containsMouse ? 1 : 0

        Behavior on opacity { NumberAnimation { duration: 120 } }

        Text {
            anchors.centerIn: parent
            text: "close"
            font.family: Config.options.appearance.iconFontFamily
            font.pixelSize: 14
            color: Theme.glassTextSecondary
        }

        MouseArea {
            id: closeArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.closeRequested()
        }
    }
}
