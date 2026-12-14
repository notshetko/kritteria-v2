pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

Singleton {
    id: root

    property bool selecting: false
    property bool pendingStart: false
    property string freezePath: ""
    property string pendingFreezePath: ""
    property string targetMonitor: ""
    property string lastSavedPath: ""
    property string lastPendingPath: ""
    property string lastError: ""

    readonly property string saveDir: (Quickshell.env("HOME") || "/home/yeri") + "/Imágenes/Screenshots"
    readonly property var targetScreen: Quickshell.screens.find(s => s.name === root.targetMonitor)
        ?? Quickshell.screens[0] ?? null

    function pad(value) {
        return value < 10 ? "0" + value : "" + value
    }

    function timestamp() {
        const d = new Date()
        return "" + d.getFullYear() + root.pad(d.getMonth() + 1) + root.pad(d.getDate())
            + "-" + root.pad(d.getHours()) + root.pad(d.getMinutes()) + root.pad(d.getSeconds())
    }

    function cleanupOldFreezes() {
        Quickshell.execDetached([
            "bash", "-c",
            "ls -t /tmp/kritteria-region-freeze-*.png 2>/dev/null | tail -n +6 | xargs -r rm -f"
        ])
    }

    function start() {
        if (root.selecting || root.pendingStart)
            return
        root.lastError = ""
        root.lastSavedPath = ""
        root.cleanupOldFreezes()
        const name = Hyprland.focusedMonitor?.name ?? Quickshell.screens[0]?.name ?? ""
        if (name === "") {
            root.lastError = "No hay monitor activo"
            return
        }
        root.targetMonitor = name
        root.freezePath = ""
        root.pendingFreezePath = "/tmp/kritteria-region-freeze-" + Date.now() + ".png"
        root.pendingStart = true
        freezeProc.command = ["grim", "-o", name, root.pendingFreezePath]
        freezeProc.running = true
    }

    function cancel() {
        root.pendingStart = false
        root.selecting = false
        root.freezePath = ""
    }

    function capture(x, y, w, h) {
        root.pendingStart = false
        root.selecting = false
        root.freezePath = ""
        const width = Math.round(w)
        const height = Math.round(h)
        if (width < 4 || height < 4) {
            root.lastError = "Selección demasiado pequeña"
            return
        }
        const geometry = Math.round(x) + "," + Math.round(y) + " " + width + "x" + height
        root.lastPendingPath = root.saveDir + "/screenshot-" + root.timestamp() + ".png"
        captureProc.command = [
            "bash", "-c",
            'set -e; grim -g "$3" "$1"; wl-copy < "$1"; mkdir -p "$(dirname "$2")"; cp "$1" "$2"; rm -f "$1"',
            "kritteria-shot", "/tmp/kritteria-region-shot.png", root.lastPendingPath, geometry
        ]
        captureProc.running = true
    }

    Process {
        id: freezeProc
        onExited: code => {
            if (!root.pendingStart)
                return
            root.pendingStart = false
            if (code === 0) {
                root.freezePath = root.pendingFreezePath
                root.selecting = true
            } else {
                root.lastError = "No se pudo congelar la pantalla"
            }
        }
    }

    Process {
        id: captureProc
        onExited: code => {
            if (code === 0) {
                root.lastSavedPath = root.lastPendingPath
                root.lastError = ""
            } else {
                root.lastError = "No se pudo guardar la captura"
            }
        }
    }
}
