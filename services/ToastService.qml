pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

// Aviso breve para confirmar cambios de configuración ("Wi-Fi activado", etc.).
Singleton {
    id: root

    property string message: ""
    property string icon: "check_circle"
    property bool visible: false
    property int revision: 0

    Timer {
        id: hideTimer
        interval: 1700
        repeat: false
        onTriggered: root.visible = false
    }

    function show(text, glyph) {
        const msg = String(text ?? "")
        if (msg.length === 0)
            return
        root.message = msg
        root.icon = glyph && String(glyph).length > 0 ? String(glyph) : "check_circle"
        root.revision++
        root.visible = true
        hideTimer.restart()
    }

    function hide() {
        hideTimer.stop()
        root.visible = false
    }
}
