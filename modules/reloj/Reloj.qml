import Quickshell
import QtQuick

Row {
    spacing: 12

    SystemClock {
        id: reloj
        precision: SystemClock.Minutes
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: Qt.formatDateTime(reloj.date, "ddd, dd/MM")
        color: "white"
        font.pixelSize: 15
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 64
        height: 28
        radius: 14
        color: "#8e7cc3"

        Text {
            anchors.centerIn: parent
            text: Qt.formatDateTime(reloj.date, "hh:mm")
            color: "white"
            font.bold: true
        }
    }
}
