pragma ComponentBehavior: Bound

import QtQuick
import qs.config

Rectangle {
    id: root

    property string icon: ""
    property string title: ""
    property string subtitle: ""
    property bool active: false
    property bool accentWhenActive: true

    signal toggled()

    implicitWidth: 150
    implicitHeight: 52
    radius: 14
    color: {
        if (root.active && root.accentWhenActive)
            return Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.22)
        if (area.containsMouse)
            return Theme.hoverBackground
        return Theme.surfaceContainer
    }
    border.width: 1
    border.color: (root.active && root.accentWhenActive)
        ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.55)
        : "transparent"

    Behavior on color { ColorAnimation { duration: 150 } }

    Row {
        anchors.fill: parent
        anchors.margins: 9
        spacing: 9

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 34
            height: 34
            radius: 11
            color: (root.active && root.accentWhenActive) ? Theme.accent : Theme.surfaceContainerHigh

            Behavior on color { ColorAnimation { duration: 150 } }

            Text {
                anchors.centerIn: parent
                text: root.icon
                font.family: Config.options.appearance.iconFontFamily
                font.pixelSize: 19
                color: (root.active && root.accentWhenActive) ? Theme.accentText : Theme.textPrimary
            }
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 52
            spacing: 1

            Text {
                width: parent.width
                text: root.title
                color: Theme.textPrimary
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 11
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }
            Text {
                width: parent.width
                text: root.subtitle
                color: Theme.textSecondary
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 9
                elide: Text.ElideRight
                visible: root.subtitle !== ""
            }
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }
}
