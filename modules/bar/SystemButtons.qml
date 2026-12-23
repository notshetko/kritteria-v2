pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import qs.config
import qs.services
import qs.modules.botones

// Botón circular de bandeja del sistema (cuadrícula). Abre TrayPanel.
Rectangle {
    id: root

    property bool vertical: false
    readonly property bool hovered: area.containsMouse
    readonly property bool active: UiState.trayOpen

    implicitWidth: 34
    implicitHeight: 34
    width: implicitWidth
    height: implicitHeight
    radius: 17
    color: root.active ? Theme.mint : (root.hovered ? Theme.glassCardHover : Theme.glassSoft)
    border.width: 1
    border.color: root.active ? "transparent" : Theme.glassBorderStrong

    Behavior on color { ColorAnimation { duration: 140 } }

    Text {
        anchors.centerIn: parent
        text: "qr_code_2"
        font.family: Config.options.appearance.iconFontFamily
        font.pixelSize: 19
        color: root.active ? Theme.mintText : (root.hovered ? Theme.glassText : Theme.mint)
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: UiState.toggleTray()
        ToolTip.visible: area.containsMouse
        ToolTip.text: "Bandeja del sistema"
        ToolTip.delay: 400
    }

    // La campana de notificaciones se conserva en el extremo si hay avisos.
    Rectangle {
        visible: NotificationService.count > 0
        width: 14
        height: 14
        radius: 7
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.rightMargin: -3
        anchors.topMargin: -3
        color: Theme.mint
        Text {
            anchors.centerIn: parent
            text: NotificationService.count > 9 ? "9+" : String(NotificationService.count)
            color: Theme.mintText
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 7
            font.weight: Font.Bold
        }
    }
}
