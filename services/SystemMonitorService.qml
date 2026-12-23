pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

// Métricas ligeras para los widgets de sistema (CPU, RAM, disco).
Singleton {
    id: root

    property int cpu: 0
    property int ram: 0
    property int disk: 0

    readonly property string metricsScript: [
        "read -r _ u n s i w irq sirq st rest < /proc/stat",
        "t1=$((u+n+s+i+w+irq+sirq+st)); it1=$((i+w))",
        "sleep 0.15",
        "read -r _ u n s i w irq sirq st rest < /proc/stat",
        "t2=$((u+n+s+i+w+irq+sirq+st)); it2=$((i+w))",
        "dt=$((t2-t1)); di=$((it2-it1))",
        "if [ \"$dt\" -gt 0 ]; then cpu=$((100 - di * 100 / dt)); else cpu=0; fi",
        "ram=$(awk '/MemTotal/ {t=$2} /MemAvailable/ {a=$2} END {if (t > 0) printf \"%d\", (t - a) * 100 / t; else print 0}' /proc/meminfo)",
        "disk=$(df --output=pcent / 2>/dev/null | tail -n 1 | tr -dc '0-9')",
        "echo \"$cpu ${ram:-0} ${disk:-0}\""
    ].join("\n")

    function clamp(value) {
        const n = Number(value)
        if (!Number.isFinite(n))
            return 0
        return Math.max(0, Math.min(100, Math.round(n)))
    }

    function refresh() {
        if (!proc.running)
            proc.running = true
    }

    Process {
        id: proc
        command: ["bash", "-c", root.metricsScript]
        stdout: StdioCollector {
            onStreamFinished: {
                const parts = text.trim().split(/\s+/).map(v => Number(v))
                if (parts.length >= 3) {
                    root.cpu = root.clamp(parts[0])
                    root.ram = root.clamp(parts[1])
                    root.disk = root.clamp(parts[2])
                }
            }
        }
        onExited: refreshSoon.restart()
    }

    Timer {
        interval: 2000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    Timer {
        id: refreshSoon
        interval: 160
        repeat: false
        onTriggered: root.refresh()
    }

    Component.onCompleted: root.refresh()
}
