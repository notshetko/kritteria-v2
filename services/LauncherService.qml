pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

// Lanzador: aplicaciones recientes persistentes y apertura en un workspace.
Singleton {
    id: root

    property var recentIds: []
    property string dragAppId: ""

    readonly property string stateDir: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/kritteria-v2"
    readonly property string filePath: root.stateDir + "/recent-apps.json"

    function entryForId(id) {
        if (!id)
            return null
        let entry = null
        try {
            entry = DesktopEntries.heuristicLookup(id)
        } catch (e) {
            entry = null
        }
        if (entry)
            return entry
        const apps = DesktopEntries.applications.values
        return apps.find(a => a.id === id) ?? null
    }

    function iconForId(id) {
        const entry = root.entryForId(id)
        return Quickshell.iconPath(entry?.icon || id || "", "application-x-executable")
    }

    function iconForEntry(entry) {
        if (!entry)
            return ""
        return Quickshell.iconPath(entry.icon || entry.id || "", "application-x-executable")
    }

    function record(id) {
        if (!id)
            return
        const next = [id]
        for (const existing of root.recentIds) {
            if (existing !== id && next.length < 10)
                next.push(existing)
        }
        root.recentIds = next
        stateView.setText(JSON.stringify(next, null, 2))
    }

    function launch(entry, workspace) {
        if (!entry)
            return
        if (workspace) {
            Hyprland.dispatch(Hyprland.usingLua
                ? "hl.dsp.focus({ workspace = " + workspace + " })"
                : "workspace " + workspace)
        }
        try {
            entry.execute()
        } catch (e) {
            console.warn("LauncherService: no se pudo lanzar", entry?.id, e)
        }
        root.record(entry.id)
    }

    function launchId(id, workspace) {
        const entry = root.entryForId(id)
        if (entry)
            root.launch(entry, workspace)
        return entry !== null
    }

    function recentEntries() {
        const out = []
        for (const id of root.recentIds) {
            const entry = root.entryForId(id)
            if (entry)
                out.push(entry)
        }
        return out
    }

    Process {
        command: ["mkdir", "-p", root.stateDir]
        running: true
    }

    FileView {
        id: stateView
        path: root.filePath
        onLoaded: {
            try {
                const parsed = JSON.parse(stateView.text())
                if (Array.isArray(parsed))
                    root.recentIds = parsed.filter(v => typeof v === "string")
            } catch (e) {
                console.warn("LauncherService: no se pudo parsear recientes", e)
            }
        }
        onLoadFailed: error => {
            if (error !== FileViewError.FileNotFound)
                console.warn("LauncherService: no se pudo cargar recientes", error)
        }
    }
}
