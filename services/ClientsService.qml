pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

// Lista de clientes de Hyprland (hyprctl clients -j) para el dock y el overview:
// permite cerrar ventanas y moverlas entre workspaces.
Singleton {
    id: root

    property var clients: []

    readonly property var aliases: ({
        "spotify-launcher": ["spotify"],
        "com.discord.libdiscord": ["com.discord.libdiscord", "discord", "vesktop"],
        "com.discordapp.discord": ["com.discord.libdiscord", "discord", "vesktop"],
        "steam": ["steam"],
        "kitty": ["kitty"]
    })

    function norm(value) {
        return String(value ?? "").toLowerCase()
    }

    function aliasesFor(appId) {
        const n = root.norm(appId)
        const out = [n]
        for (const key in root.aliases) {
            const k = root.norm(key)
            const list = root.aliases[key].map(v => root.norm(v))
            if (n === k || list.indexOf(n) !== -1) {
                if (out.indexOf(k) === -1) out.push(k)
                for (const a of list)
                    if (out.indexOf(a) === -1) out.push(a)
            }
        }
        return out
    }

    function sameApp(a, b) {
        if (!a || !b)
            return false
        return root.aliasesFor(b).indexOf(root.norm(a)) !== -1
    }

    function clientsForApp(appId) {
        return (root.clients || []).filter(c => root.sameApp(c.appid ?? c.class ?? c.initialClass ?? "", appId))
    }

    function refresh() {
        if (!proc.running)
            proc.running = true
    }

    function moveToWorkspace(address, workspace) {
        if (!address || !workspace)
            return
        if (Hyprland.usingLua)
            Hyprland.dispatch("hl.dsp.window.move({ workspace = " + workspace + ", window = \"address:" + address + "\" })")
        else
            Hyprland.dispatch("movetoworkspacesilent " + workspace + ",address:" + address)
        refreshSoon.restart()
    }

    function moveAppToWorkspace(appId, workspace) {
        const list = root.clientsForApp(appId)
        for (const c of list)
            root.moveToWorkspace(c.address, workspace)
        return list.length
    }

    function focusApp(appId) {
        const list = root.clientsForApp(appId)
        if (list.length === 0)
            return false
        const c = list[0]
        if (Hyprland.usingLua)
            Hyprland.dispatch("hl.dsp.focus({ window = \"address:" + c.address + "\" })")
        else
            Hyprland.dispatch("focuswindow address:" + c.address)
        refreshSoon.restart()
        return true
    }

    function closeApp(appId) {
        const list = root.clientsForApp(appId)
        for (const c of list)
            Hyprland.dispatch(Hyprland.usingLua
                ? "hl.dsp.window.close({ window = \"address:" + c.address + "\" })"
                : "closewindow address:" + c.address)
        refreshSoon.restart()
        return list.length
    }

    Process {
        id: proc
        command: ["hyprctl", "clients", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const parsed = JSON.parse(text)
                    root.clients = Array.isArray(parsed) ? parsed : []
                } catch (e) {
                    console.warn("ClientsService: no se pudo parsear hyprctl clients", e)
                }
            }
        }
    }

    Timer {
        interval: 2500
        repeat: true
        running: true
        onTriggered: root.refresh()
    }

    Timer {
        id: refreshSoon
        interval: 280
        repeat: false
        onTriggered: root.refresh()
    }

    Component.onCompleted: root.refresh()
}
