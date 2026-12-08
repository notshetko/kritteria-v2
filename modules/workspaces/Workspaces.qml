import Quickshell.Hyprland
import QtQuick

Row {
    id: root
    spacing: 6

    // Cuántos puntitos mostrar
    property int cantidad: 6

    Repeater {
        model: root.cantidad

        Rectangle {
            required property int index
            property int numero: index + 1
            property bool activo: Hyprland.focusedWorkspace?.id === numero
            property bool ocupado: Hyprland.workspaces.values.find(w => w.id === numero) !== undefined

            anchors.verticalCenter: parent.verticalCenter
            width: activo ? 28 : 10
            height: 10
            radius: 5
            color: activo ? "#cba6f7" : ocupado ? "#a6adc8" : "#45475a"

            Behavior on width {
                NumberAnimation { duration: 150 }
            }
        }
    }
}
