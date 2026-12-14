pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris

Singleton {
    id: root

    property var values: []
    property bool forceActive: false
    readonly property bool anyPlaying: Mpris.players.values.some(p => p.isPlaying)
    readonly property bool active: forceActive || anyPlaying

    Process {
        id: cavaProc
        command: ["cava", "-p", Quickshell.shellPath("cava.conf")]
        running: root.active
        stdout: SplitParser {
            onRead: line => {
                const parsed = line.split(";").map(v => parseFloat(v)).filter(v => !isNaN(v))
                if (parsed.length > 0)
                    root.values = parsed
            }
        }
        onRunningChanged: {
            if (!running)
                root.values = []
        }
    }
}
