pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland

Singleton {
    id: root

    property string layoutName: ""
    property string mainKeyboardName: ""
    property var layoutCodes: ({})
    readonly property string layoutCode: layoutCodes[layoutName] ?? layoutName

    function nextLayout() {
        Quickshell.execDetached(["hyprctl", "switchxkblayout", "all", "next"])
    }

    Process {
        command: ["cat", "/usr/share/X11/xkb/rules/base.lst"]
        running: true
        stdout: StdioCollector {
            id: listCollector
            onStreamFinished: {
                const table = {}
                let section = ""
                for (const raw of listCollector.text.split("\n")) {
                    const line = raw.trim()
                    if (line.startsWith("!")) {
                        section = line.substring(1).trim()
                        continue
                    }
                    if (section === "layout") {
                        const m = line.match(/^(\S+)\s+(.+)$/)
                        if (m) table[m[2]] = m[1]
                    } else if (section === "variant") {
                        const m = line.match(/^(\S+)\s+(\S+):\s+(.+)$/)
                        if (m) table[m[3]] = m[2]
                    }
                }
                root.layoutCodes = table
            }
        }
    }

    Process {
        command: ["hyprctl", "-j", "devices"]
        running: true
        stdout: StdioCollector {
            id: devicesCollector
            onStreamFinished: {
                try {
                    const keyboards = JSON.parse(devicesCollector.text).keyboards
                    const mainKb = keyboards.find(t => t.main) ?? keyboards[0]
                    if (mainKb?.name)
                        root.mainKeyboardName = mainKb.name
                    if (mainKb?.active_keymap)
                        root.layoutName = mainKb.active_keymap
                } catch (e) {
                    console.warn("KeyboardService: no se pudo leer hyprctl devices", e)
                }
            }
        }
    }

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "activelayout") {
                const comma = event.data.indexOf(",")
                if (comma < 0)
                    return
                const keyboardName = event.data.substring(0, comma).trim()
                if (root.mainKeyboardName && keyboardName !== root.mainKeyboardName)
                    return
                root.layoutName = event.data.substring(comma + 1).trim()
            }
        }
    }
}
