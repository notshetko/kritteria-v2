pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.config
import qs.modules.bar.island
import qs.services

// Pill de reloj + forma de onda (mockup: cápsula oscura a la derecha).
Rectangle {
    id: root

    property bool vertical: false
    readonly property bool hovered: area.containsMouse

    implicitWidth: root.vertical ? 28 : (content.implicitWidth + 22)
    implicitHeight: root.vertical ? 28 : 32
    width: implicitWidth
    height: implicitHeight
    radius: 13
    color: root.hovered ? Theme.glassCardHover : Theme.glassSoft
    border.width: 1
    border.color: root.hovered ? Theme.glassBorderStrong : Theme.glassBorder

    Behavior on color { ColorAnimation { duration: 140 } }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Row {
        id: content
        anchors.centerIn: parent
        spacing: 9

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(clock.date, "hh:mm")
            color: Theme.glassText
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 12
            font.weight: Font.Bold
        }
        Rectangle {
            visible: !root.vertical
            anchors.verticalCenter: parent.verticalCenter
            width: 1
            height: 16
            color: Theme.glassBorderStrong
        }
        IslandVisualizer {
            anchors.verticalCenter: parent.verticalCenter
            visible: !root.vertical && Config.options.island.showVisualizer
            bars: 12
            barWidth: 2.5
            barSpacing: 2
            maxBarHeight: 18
            minBarHeight: 3
            barOpacity: 0.8
            color: Theme.mint
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: IslandState.openPage("calendar")
    }
}
