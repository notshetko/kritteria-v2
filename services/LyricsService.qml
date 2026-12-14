pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris

Singleton {
    id: root

    readonly property var players: Mpris.players.values
    readonly property var player: {
        const playing = root.players.find(p => p.isPlaying)
        return playing ?? root.players[0] ?? null
    }

    property var lines: []
    property string plain: ""
    property int activeIndex: -1
    property string status: "idle"
    property string source: ""
    readonly property bool synced: root.status === "ok" && root.lines.length > 0 && root.lines[0].t !== undefined

    readonly property string trackKey: root.player
        ? ((root.player.trackTitle ?? "") + "|" + (root.player.trackArtist ?? "") + "|" + Math.floor(root.player.length ?? 0))
        : ""

    property real basePosition: 0
    property real baseTime: Date.now()

    property bool demoMode: false
    property real demoStarted: 0

    function currentPosition() {
        if (root.demoMode)
            return (Date.now() - root.demoStarted) / 1000
        if (!root.player)
            return 0
        if (root.player.isPlaying)
            return root.basePosition + (Date.now() - root.baseTime) / 1000
        return root.basePosition
    }

    function indexAt(pos) {
        const arr = root.lines
        let low = 0
        let high = arr.length - 1
        let result = -1
        while (low <= high) {
            const mid = (low + high) >> 1
            if ((arr[mid].t ?? 0) <= pos) {
                result = mid
                low = mid + 1
            } else {
                high = mid - 1
            }
        }
        return result
    }

    function updateIndex() {
        if (!root.synced)
            return
        const idx = root.indexAt(root.currentPosition())
        if (idx !== root.activeIndex)
            root.activeIndex = idx
    }

    function lineAt(i) {
        if (i < 0 || i >= root.lines.length)
            return ""
        return root.lines[i].text ?? ""
    }

    function reset() {
        root.lines = []
        root.plain = ""
        root.activeIndex = -1
        root.source = ""
        root.status = "loading"
    }

    function reload() {
        fetchProc.running = false
        root.demoMode = false
        root.reset()
        const p = root.player
        if (!p) {
            root.status = "idle"
            return
        }
        const title = (p.trackTitle ?? "").trim()
        const artist = (p.trackArtist ?? "").trim()
        if (!title || !artist) {
            root.status = "no_info"
            return
        }
        root.basePosition = Math.max(0, p.position ?? 0)
        root.baseTime = Date.now()
        fetchProc.command = [
            "python3",
            Quickshell.shellPath("scripts/lyrics/fetch-lrclib.py"),
            title, artist, p.trackAlbum ?? "", String(Math.floor(p.length ?? 0))
        ]
        fetchProc.running = true
    }

    function resync() {
        if (root.demoMode || !root.player)
            return
        root.player.positionChanged()
        root.basePosition = Math.max(0, root.player.position ?? 0)
        root.baseTime = Date.now()
        root.updateIndex()
    }

    function startDemo() {
        fetchProc.running = false
        root.demoMode = true
        root.demoStarted = Date.now() - 7000
        root.lines = [
            { t: 0.0, text: "Is this the real life?" },
            { t: 3.0, text: "Is this just fantasy?" },
            { t: 6.0, text: "Caught in a landslide, no escape from reality" },
            { t: 9.5, text: "Open your eyes, look up to the skies and see" },
            { t: 13.0, text: "I'm just a poor boy, I need no sympathy" },
            { t: 16.5, text: "Because I'm easy come, easy go" },
            { t: 20.0, text: "Little high, little low" }
        ]
        root.plain = ""
        root.source = "Demo"
        root.status = "ok"
        root.activeIndex = -1
        root.updateIndex()
    }

    function stopDemo() {
        root.demoMode = false
        root.reload()
    }

    Process {
        id: fetchProc
        stdout: SplitParser {
            onRead: line => {
                if (root.demoMode)
                    return
                const data = line.trim()
                if (!data)
                    return
                let result
                try {
                    result = JSON.parse(data)
                } catch (e) {
                    return
                }
                if (result.status === "ok") {
                    root.lines = Array.isArray(result.lines) ? result.lines : []
                    root.plain = result.plain ?? ""
                    root.source = result.source ?? "LRCLIB"
                    root.activeIndex = -1
                    root.status = "ok"
                    root.updateIndex()
                } else {
                    root.status = result.status ?? "not_found"
                }
            }
        }
        onExited: code => {
            if (!root.demoMode && root.status === "loading")
                root.status = "not_found"
        }
    }

    Timer {
        id: fetchDebounce
        interval: 220
        onTriggered: {
            if (!root.demoMode)
                root.reload()
        }
    }

    Timer {
        id: tickTimer
        interval: 100
        repeat: true
        running: root.synced && (root.demoMode || (root.player?.isPlaying ?? false))
        onTriggered: root.updateIndex()
    }

    Timer {
        id: driftTimer
        interval: 5000
        repeat: true
        running: root.synced && !root.demoMode && (root.player?.isPlaying ?? false)
        onTriggered: root.resync()
    }

    onTrackKeyChanged: fetchDebounce.restart()
    onPlayerChanged: fetchDebounce.restart()

    Connections {
        target: root.player
        function onPlaybackStateChanged() { root.resync() }
    }

    Component.onCompleted: root.reload()
}
