pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

Singleton {
    id: root

    property var widgets: []
    property bool loaded: false

    readonly property bool locked: Config.options.desktop.widgetsLocked
    readonly property string filePath: Config.configDir + "/desktop-widgets.json"

    function defaultWidgets() {
        return [
            { id: "viz-1", type: "cavaVisualizer", x: 60, y: 60, w: 380, h: 170, mode: "bars" },
            { id: "viz-2", type: "cavaVisualizer", x: 480, y: 90, w: 300, h: 300, mode: "ring" }
        ]
    }

    function save() {
        const data = []
        for (let i = 0; i < root.widgets.length; i++) {
            const w = root.widgets[i]
            data.push({
                id: w.id,
                type: w.type,
                x: Math.round(w.x),
                y: Math.round(w.y),
                w: w.w,
                h: w.h,
                mode: w.mode
            })
        }
        fileView.setText(JSON.stringify(data, null, 2))
    }

    function add(type) {
        const next = root.widgets.slice()
        next.push({
            id: "w" + Date.now(),
            type: type,
            x: 40 + (next.length * 28) % 220,
            y: 40 + (next.length * 28) % 160,
            w: 360,
            h: 170,
            mode: "bars"
        })
        root.widgets = next
        root.save()
    }

    function remove(id) {
        root.widgets = root.widgets.filter(w => w.id !== id)
        root.save()
    }

    function removeLast() {
        if (root.widgets.length === 0)
            return
        root.remove(root.widgets[root.widgets.length - 1].id)
    }

    function update(id, patch) {
        const next = []
        for (let i = 0; i < root.widgets.length; i++) {
            const w = root.widgets[i]
            if (w.id === id) {
                const copy = {}
                for (const k in w) copy[k] = w[k]
                for (const k2 in patch) copy[k2] = patch[k2]
                next.push(copy)
            } else {
                next.push(w)
            }
        }
        root.widgets = next
    }

    function commit() {
        root.save()
    }

    function toggleLock() {
        Config.options.desktop.widgetsLocked = !Config.options.desktop.widgetsLocked
    }

    function cycleFirstVisualizer() {
        for (let i = 0; i < root.widgets.length; i++) {
            if (root.widgets[i].type === "cavaVisualizer") {
                root.update(root.widgets[i].id, { mode: root.nextMode(root.widgets[i].mode) })
                root.save()
                return
            }
        }
    }

    function nextMode(mode) {
        const modes = ["bars", "mirror", "ring", "dots"]
        const i = modes.indexOf(mode)
        return modes[(i + 1) % modes.length]
    }

    Process {
        id: mkdirProc
        command: ["mkdir", "-p", Config.configDir]
        onExited: {
            if (!root.loaded) {
                root.widgets = root.defaultWidgets()
                root.save()
                root.loaded = true
            }
        }
    }

    FileView {
        id: fileView
        path: root.filePath
        onLoaded: {
            try {
                const parsed = JSON.parse(fileView.text())
                if (Array.isArray(parsed))
                    root.widgets = parsed
            } catch (e) {
                console.warn("DesktopWidgets: no se pudo parsear", e)
            }
            root.loaded = true
        }
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound) {
                mkdirProc.running = true
            } else {
                root.loaded = true
            }
        }
    }
}
