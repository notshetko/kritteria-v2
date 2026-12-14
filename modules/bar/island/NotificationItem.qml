pragma ComponentBehavior: Bound

import QtQuick
import qs.config

Rectangle {
    id: root

    property string icon: "notifications"
    property string title: ""
    property string body: ""
    property string timeLabel: ""
    property color accentColor: Theme.accent

    signal closeRequested()

    implicitHeight: content.implicitHeight + 16
    radius: 12
    color: area.containsMouse ? Theme.hoverBackground : Theme.surfaceContainer

    Behavior on color { ColorAnimation { duration: 120 } }

    Column {
        id: content
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: 10
        anchors.rightMargin: 26
        spacing: 2

        Row {
            width: parent.width
            spacing: 7

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.icon || "notifications"
                font.family: Config.options.appearance.iconFontFamily
                font.pixelSize: 15
                color: root.accentColor
            }
            Text {
                width: parent.width - 22 - (timeText.visible ? timeText.width + 6 : 0)
                anchors.verticalCenter: parent.verticalCenter
                text: root.title
                color: Theme.textPrimary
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
                color: Theme.textMuted
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 9
            }
        }

        Text {
            width: parent.width
            visible: root.body !== ""
            text: root.body
            color: Theme.textSecondary
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 9
            elide: Text.ElideRight
            maximumLineCount: 1
        }
    }

    Text {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 7
        text: "close"
        font.family: Config.options.appearance.iconFontFamily
        font.pixelSize: 13
        color: Theme.textMuted
        MouseArea {
            anchors.fill: parent
            anchors.margins: -5
            cursorShape: Qt.PointingHandCursor
            onClicked: root.closeRequested()
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        z: -1
    }
}
