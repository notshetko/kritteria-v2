pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import qs.config

Rectangle {
    id: root

    property string icon: ""
    property string title: ""
    property string subtitle: ""
    property bool active: false
    property bool accentWhenActive: true
    property bool alert: false
    property bool expandable: false
    property bool expanded: false

    signal toggled()
    signal expandRequested()

    implicitWidth: 150
    implicitHeight: 58
    radius: 16
    color: (root.active && root.accentWhenActive)
        ? Qt.rgba(0.050, 0.285, 0.270, 0.86)
        : (area.containsMouse ? Theme.glassCardHover : Theme.glassCard)
    border.width: 1
    border.color: (root.active && root.accentWhenActive)
        ? Qt.rgba(Theme.mint.r, Theme.mint.g, Theme.mint.b, 0.34)
        : (root.expanded ? Theme.glassBorderStrong : Theme.glassBorder)

    Behavior on color { ColorAnimation { duration: 160 } }

    Row {
        anchors.fill: parent
        anchors.leftMargin: 9
        anchors.rightMargin: root.expandable ? 4 : 9
        anchors.topMargin: 8
        anchors.bottomMargin: 8
        spacing: 9

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 34
            height: 34
            radius: 11
            color: root.active && root.accentWhenActive
                ? (root.alert ? Theme.danger : Theme.mint)
                : Theme.glassSoft
            border.width: 1
            border.color: root.active && root.accentWhenActive
                ? "transparent"
                : Theme.glassBorder

            Behavior on color { ColorAnimation { duration: 160 } }

            Text {
                anchors.centerIn: parent
                text: root.icon
                font.family: Config.options.appearance.iconFontFamily
                font.pixelSize: 19
                color: root.active && root.accentWhenActive
                    ? (root.alert ? Theme.accentText : Theme.mintText)
                    : Theme.glassTextSecondary
            }
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 34 - parent.spacing - (expandBtn.visible ? expandBtn.width + 4 : 0)
            spacing: 2

            Text {
                width: parent.width
                text: root.title
                color: Theme.glassText
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 11
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }
            Text {
                width: parent.width
                text: root.subtitle
                color: root.active && root.accentWhenActive
                    ? Qt.rgba(0.75, 0.96, 0.93, 0.85)
                    : Theme.glassTextSecondary
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 9
                elide: Text.ElideRight
                visible: root.subtitle !== ""
            }
        }
    }

    Rectangle {
        id: expandBtn
        visible: root.expandable
        z: 3
        width: 22
        height: 34
        radius: 9
        anchors.right: parent.right
        anchors.rightMargin: 5
        anchors.verticalCenter: parent.verticalCenter
        color: expandArea.containsMouse || root.expanded ? Theme.mintSoft : "transparent"

        Text {
            anchors.centerIn: parent
            text: root.expanded ? "expand_less" : "expand_more"
            font.family: Config.options.appearance.iconFontFamily
            font.pixelSize: 17
            color: root.expanded ? Theme.mint : Theme.glassTextSecondary
        }

        MouseArea {
            id: expandArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.expandRequested()
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        anchors.rightMargin: root.expandable ? 28 : 0
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }
}
