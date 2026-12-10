import QtQuick

Rectangle {
    id: root

    property string icon: ""
    property string title: ""
    signal activated()

    implicitWidth: Math.min(128, label.implicitWidth + 32)
    implicitHeight: 24
    radius: 12
    color: area.containsMouse ? "#39394a" : "#292936"

    Row {
        anchors.centerIn: parent
        spacing: 5
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.icon
            font.family: "Material Symbols Rounded"
            font.pixelSize: 13
            color: root.icon === "fiber_manual_record" ? "#f38ba8" : "#cba6f7"
        }
        Text {
            id: label
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, 84)
            text: root.title
            elide: Text.ElideRight
            color: "#dedee8"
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
