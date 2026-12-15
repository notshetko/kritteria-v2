pragma ComponentBehavior: Bound

import Quickshell
import QtQuick
import qs.config

Row {
    id: root

    spacing: 8

    SystemClock {
        id: reloj
        precision: SystemClock.Minutes
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: Qt.formatDateTime(reloj.date, "ddd, dd/MM")
        color: Theme.textSecondary
        font.family: Config.options.appearance.fontFamily
        font.pixelSize: 10
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 1
        height: 14
        color: Theme.separator
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: Qt.formatDateTime(reloj.date, "hh:mm")
        color: Theme.textPrimary
        font.family: Config.options.appearance.fontFamily
        font.pixelSize: 12
        font.weight: Font.DemiBold
    }
}
