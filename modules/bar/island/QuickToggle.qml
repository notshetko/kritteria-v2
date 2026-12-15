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
    implicitHeight: 54
    radius: 18
    color: (root.active && root.accentWhenActive)
        ? Theme.primaryContainer
        : (area.containsMouse ? Theme.hoverBackground : Theme.controlBackground)

    Behavior on color { ColorAnimation { duration: 160 } }

    Row {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 10

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 32
            height: 32
            radius: 10
            color: (root.active && root.accentWhenActive) ? Theme.primary : Theme.surfaceContainerHigh

            Behavior on color { ColorAnimation { duration: 160 } }

            Text {
                anchors.centerIn: parent
                text: root.icon
                font.family: Config.options.appearance.iconFontFamily
                font.pixelSize: 18
                color: (root.active && root.accentWhenActive) ? Theme.primaryText : Theme.textSecondary
            }
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 52
            spacing: 2

            Text {
                width: parent.width
                text: root.title
                color: (root.active && root.accentWhenActive) ? Theme.primaryContainerText : Theme.textPrimary
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 11
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }
            Text {
                width: parent.width
                text: root.subtitle
                color: (root.active && root.accentWhenActive) ? Theme.primaryContainerText : Theme.textSecondary
                opacity: 0.75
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
