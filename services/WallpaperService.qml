pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property var outputs: []
    property bool available: true
    property string lastError: ""

    readonly property var primary: {
        const list = root.outputs || []
        return list.find(o => o && o.connected && o.name !== "FALLBACK")
            ?? list.find(o => o && o.name !== "FALLBACK")
            ?? list[0] ?? null
    }

    readonly property string currentPath: root.primary ? (root.primary.path ?? "") : ""
    readonly property string currentName: root.fileName(root.currentPath)
    readonly property string currentType: root.primary ? (root.primary.type ?? "") : ""
    readonly property string currentMonitor: root.primary ? (root.primary.name ?? "") : ""
    readonly property bool video: root.currentType === "video"
    readonly property bool paused: root.primary
        ? ((root.primary.paused ?? false) || (root.primary.manual_paused ?? false))
        : false
    readonly property bool muted: root.primary ? (root.primary.mute ?? false) : false
    readonly property int volume: root.primary ? (root.primary.volume ?? 0) : 0

    function fileName(path) {
        const text = String(path ?? "")
        if (text === "")
            return ""
        const parts = text.split("/")
        return parts[parts.length - 1] || text
    }

    function applyJson(raw) {
        if (!raw || raw.trim() === "")
            return
        try {
            const data = JSON.parse(raw)
            root.outputs = Array.isArray(data.outputs) ? data.outputs : []
            root.available = true
            root.lastError = ""
        } catch (e) {
            root.lastError = "Respuesta inválida de skwd-helm"
        }
    }

    function refresh() {
        if (currentProc.running)
            return
        currentProc.running = true
    }

    function run(args) {
        Quickshell.execDetached(["skwd-helm"].concat(args))
        refreshSoon.restart()
    }

    function picker() {
        Quickshell.execDetached(["skwd-wall-v2"])
    }

    function mixer() {
        Quickshell.execDetached(["skwd-wall-v2", "--mixer"])
    }

    function random() { root.run(["random"]) }
    function next() { root.run(["next"]) }
    function prev() { root.run(["prev"]) }
    function retheme() { root.run(["retheme"]) }
    function pause() { root.run(["pause"]) }
    function resume() { root.run(["resume"]) }
    function togglePause() { root.paused ? root.resume() : root.pause() }
    function toggleMute() { root.muted ? root.run(["unmute"]) : root.run(["mute"]) }
    function apply(target) { if (target) root.run(["apply", String(target)]) }

    function history(direction) {
        root.run([direction])
    }

    Process {
        id: currentProc
        command: ["skwd-helm", "current", "--json"]
        stdout: StdioCollector {
            id: currentOut
            onStreamFinished: root.applyJson(currentOut.text)
        }
        onExited: code => {
            if (code !== 0) {
                root.available = false
                root.lastError = "skwd-helm no disponible"
            }
        }
    }

    Timer {
        id: refreshSoon
        interval: 450
        onTriggered: root.refresh()
    }

    Timer {
        interval: 6000
        repeat: true
        running: true
        onTriggered: root.refresh()
    }

    Component.onCompleted: root.refresh()
}
