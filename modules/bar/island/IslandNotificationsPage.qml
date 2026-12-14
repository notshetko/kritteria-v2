pragma ComponentBehavior: Bound

import QtQuick
import qs.config
import qs.services

Item {
    id: root

    implicitHeight: 150

    readonly property var items: NotificationService.notifications

    Column {
        anchors.centerIn: parent
        spacing: 6
        visible: root.items.length === 0
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "notifications_off"
            font.family: Config.options.appearance.iconFontFamily
            font.pixelSize: 28
            color: Theme.textMuted
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "No hay notificaciones"
            color: Theme.textSecondary
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 11
        }
    }

    ListView {
        anchors.fill: parent
        visible: root.items.length > 0
        model: root.items
        spacing: 6
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        delegate: NotificationItem {
            required property var modelData
            width: ListView.view.width
            icon: "notifications"
            title: modelData?.summary ?? ""
            body: modelData?.body ?? ""
            accentColor: NotificationService.urgencyColor(modelData)
            onCloseRequested: NotificationService.dismiss(modelData)
        }
    }
}
