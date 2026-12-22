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

    function lyricsDefaults() {
        return {
            showSource: true,
            enableBlur: true,
            enableBounce: true,
            enableBackground: true,
            enableGlitch: true,
            enableParticles: true,
            enableKaraokeBall: true,
            enableWaveLetters: false,
            bounceIntensity: 0.55,
            lyricFontWeight: 750,
            waveIntensity: 0.38,
            waveSpeed: 1.0,
            cloudOpacity: 0.42,
            accentMode: "album"
        }
    }

    function normalizeWidget(w) {
        if (!w || typeof w !== "object")
            return w
        if (w.type === "lyrics") {
            const defaults = root.lyricsDefaults()
            for (const k in defaults) {
                if (w[k] === undefined)
                    w[k] = defaults[k]
            }
            if (!Number.isFinite(Number(w.w)) || Number(w.w) < 500)
                w.w = 1240
            if (!Number.isFinite(Number(w.h)) || Number(w.h) < 280)
                w.h = 560
        }
        return w
    }

    function save() {
        const data = []
        for (let i = 0; i < root.widgets.length; i++) {
            const w = root.widgets[i]
            const copy = {}
            for (const k in w) {
                if (typeof w[k] !== "function")
                    copy[k] = w[k]
            }
            copy.x = Math.round(Number(w.x ?? 0))
            copy.y = Math.round(Number(w.y ?? 0))
            data.push(copy)
        }
        fileView.setText(JSON.stringify(data, null, 2))
    }

    function add(type) {
        const next = root.widgets.slice()
        const widget = {
            id: "w" + Date.now(),
            type: type,
            x: 40 + (next.length * 28) % 220,
            y: 40 + (next.length * 28) % 160,
            w: 360,
            h: 170,
            mode: "bars"
        }
        if (type === "lyrics") {
            const screen = Quickshell.screens[0]
            const screenWidth = screen ? screen.width : 1920
            const screenHeight = screen ? screen.height : 1080
            widget.w = 1240
            widget.h = 560
            widget.x = Math.max(20, Math.round((screenWidth - widget.w) / 2))
            widget.y = Math.max(60, Math.round((screenHeight - widget.h) / 2))
            const defaults = root.lyricsDefaults()
            for (const k in defaults)
                widget[k] = defaults[k]
            delete widget.mode
        }
        next.push(widget)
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

    // Persist one field without replacing the widgets array, so live delegates
    // (and open Lyrica Studio) keep their state while changes land in the JSON.
    function setWidgetField(id, key, value) {
        const list = root.widgets
        for (let i = 0; i < list.length; i++) {
            if (list[i].id === id) {
                list[i][key] = value
                root.save()
                return true
            }
        }
        return false
    }

    function setWidgetFields(id, patch) {
        const list = root.widgets
        for (let i = 0; i < list.length; i++) {
            if (list[i].id === id) {
                for (const key in patch)
                    list[i][key] = patch[key]
                root.save()
                return true
            }
        }
        return false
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
                    root.widgets = parsed.map(w => root.normalizeWidget(w))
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
