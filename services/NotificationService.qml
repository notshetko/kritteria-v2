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

    // Avisos activos que salen desde la Dynamic Island. Al expirar, la
    // notificación sigue en la bandeja (tracked), solo se oculta el popup.
    property var popups: []
    property int nextPopupUid: 1

    readonly property int popupDuration: Math.max(1500, Number(Config.options.notifications.duration ?? 5000))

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

    function showPopup(notification) {
        if (!Config.options.notifications.popups)
            return
        const entry = {
            uid: root.nextPopupUid++,
            notification: notification,
            createdAt: Date.now()
        }
        root.popups = root.popups.concat([entry])
        popupSweep.start()
    }

    function closePopup(entry) {
        if (!entry)
            return
        root.popups = root.popups.filter(p => p.uid !== entry.uid)
    }

    function closeAllPopups() {
        root.popups = []
    }

    Timer {
        id: popupSweep
        interval: 120
        repeat: true
        running: false
        onTriggered: {
            const now = Date.now()
            const next = root.popups.filter(p => now - p.createdAt < root.popupDuration)
            if (next.length !== root.popups.length)
                root.popups = next
            if (root.popups.length === 0)
                running = false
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
            root.showPopup(notification)
        }
    }
}
