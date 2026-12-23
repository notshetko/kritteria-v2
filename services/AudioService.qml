pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    readonly property var audio: sink?.audio ?? null

    readonly property real volume: audio?.volume ?? 0
    readonly property bool muted: audio?.muted ?? false
    readonly property int percent: Math.round(root.volume * 100)

    readonly property string icon: {
        if (root.muted || root.volume <= 0.001)
            return "volume_off"
        if (root.volume < 0.34)
            return "volume_down"
        return "volume_up"
    }

    function setVolume(v) {
        if (!root.audio)
            return
        root.audio.volume = Math.max(0, Math.min(1, v))
    }

    function changeVolume(delta) {
        root.setVolume(root.volume + delta)
    }

    function toggleMute() {
        if (root.audio)
            root.audio.muted = !root.audio.muted
    }

    // Nodos de audio por aplicación (mezclador del panel de sonido de la isla).
    function appNodes(isSink) {
        return Pipewire.nodes.values.filter(node =>
            node && node.isSink === isSink && node.isStream && node.audio)
    }

    readonly property list<var> outputAppNodes: root.appNodes(true)
    readonly property list<var> inputAppNodes: root.appNodes(false)

    function appNodeName(node) {
        if (!node)
            return "Aplicación"
        return node.properties["application.name"] || node.nickname || node.description || node.name || "Aplicación"
    }

    PwObjectTracker {
        objects: [root.sink, root.source]
    }
}
