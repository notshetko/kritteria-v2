pragma ComponentBehavior: Bound

import Quickshell
import QtQuick
import qs.config

Item {
    id: root

    property bool vertical: false

    implicitWidth: root.vertical ? 38 : fila.implicitWidth
    implicitHeight: root.vertical ? 30 : fila.implicitHeight

    SystemClock {
        id: reloj
        precision: SystemClock.Minutes
    }

    Row {
        id: fila
        anchors.centerIn: parent
        spacing: 8
        visible: !root.vertical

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

    Text {
        anchors.centerIn: parent
        visible: root.vertical
        text: Qt.formatDateTime(reloj.date, "hh:mm")
        color: Theme.textPrimary
        font.family: Config.options.appearance.fontFamily
        font.pixelSize: 10
        font.weight: Font.DemiBold
    }
}
