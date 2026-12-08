import QtQuick

Rectangle {
    id: root

    // Ajustes que se eligen al usar el botón
    property string icono: ""
    property bool resaltado: false

    // El "timbre": suena cuando alguien hace clic
    signal clic()

    width: 28
    height: 28
    radius: 14
    color: resaltado ? "#cba6f7" : area.containsMouse ? "#313244" : "transparent"

    Behavior on color {
        ColorAnimation { duration: 150 }
    }

    Text {
        anchors.centerIn: parent
        text: root.icono
        font.family: "Material Symbols Rounded"
        font.pixelSize: 18
        color: root.resaltado ? "#1e1e2e" : "white"
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        onClicked: root.clic()
    }
}
