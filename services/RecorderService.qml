pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool recording: false

    readonly property string recordScript: `
        if pgrep -x wf-recorder > /dev/null; then
            pkill -x wf-recorder
        else
            region="$(slurp)" || exit 1
            mkdir -p "$HOME/Videos"
            wf-recorder --pixel-format yuv420p -g "$region" -f "$HOME/Videos/grabacion_$(date +%Y-%m-%d_%H.%M.%S).mp4"
        fi
    `

    readonly property string screenshotScript: `
        region="$(slurp)" || exit 1
        dir="$HOME/Pictures/Screenshots"
        mkdir -p "$dir"
        file="$dir/screenshot_$(date +%Y-%m-%d_%H.%M.%S).png"
        grim -g "$region" - | tee "$file" | wl-copy
    `

    Process {
        id: checkProc
        command: ["pgrep", "-x", "wf-recorder"]
        onExited: (code) => {
            root.recording = (code === 0)
        }
    }

    Timer {
        interval: 1500
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: {
            if (!checkProc.running)
                checkProc.running = true
        }
    }

    function toggleRecording() {
        Quickshell.execDetached(["bash", "-c", root.recordScript])
        refreshSoon.restart()
    }

    function stopRecording() {
        Quickshell.execDetached(["pkill", "-x", "wf-recorder"])
        root.recording = false
    }

    function takeRegionScreenshot() {
        Quickshell.execDetached(["bash", "-c", root.screenshotScript])
    }

    Timer {
        id: refreshSoon
        interval: 400
        repeat: false
        onTriggered: {
            if (!checkProc.running)
                checkProc.running = true
        }
    }
}
