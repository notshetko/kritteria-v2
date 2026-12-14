pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs.config

Singleton {
    id: root

    readonly property var notifications: server.trackedNotifications.values
    readonly property int count: root.notifications.length
    readonly property bool dnd: false

    function dismiss(notification) {
        notification?.dismiss()
    }

    function dismissAll() {
        root.notifications.slice().forEach(n => n.dismiss())
    }

    function invokeAction(notification, action) {
        action?.invoke()
        notification?.dismiss()
    }

    function urgencyColor(notification) {
        switch (notification?.urgency) {
            case NotificationUrgency.Critical: return Theme.danger
            case NotificationUrgency.Low: return Theme.textMuted
            default: return Theme.accent
        }
    }

    NotificationServer {
        id: server
        actionsSupported: true
        bodySupported: true
        bodyMarkupSupported: true
        bodyHyperlinksSupported: true
        imageSupported: true
        keepOnReload: false
        persistenceSupported: false

        onNotification: notification => {
            notification.tracked = true
        }
    }
}
