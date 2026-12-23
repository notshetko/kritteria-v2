pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Lista de tareas persistente para la pestaña ToDo de la Dynamic Island.
Singleton {
    id: root

    property var items: []

    readonly property string filePath: Config.configDir + "/todos.json"

    function normalize(list) {
        const out = []
        if (!Array.isArray(list))
            return out
        for (const item of list) {
            if (!item)
                continue
            const text = String(item.text ?? "").trim()
            if (text.length === 0)
                continue
            out.push({
                id: String(item.id ?? ("t" + out.length + Date.now())),
                text: text,
                done: !!item.done,
                created: Number(item.created ?? Date.now())
            })
        }
        return out
    }

    function save() {
        fileView.setText(JSON.stringify(root.items, null, 2))
    }

    function add(text) {
        const value = String(text ?? "").trim()
        if (value.length === 0)
            return
        const next = root.items.slice()
        next.push({ id: "t" + Date.now() + "_" + next.length, text: value, done: false, created: Date.now() })
        root.items = next
        root.save()
    }

    function toggle(id) {
        root.items = root.items.map(item => item.id === id
            ? { id: item.id, text: item.text, done: !item.done, created: item.created }
            : item)
        root.save()
    }

    function remove(id) {
        root.items = root.items.filter(item => item.id !== id)
        root.save()
    }

    function clearDone() {
        root.items = root.items.filter(item => !item.done)
        root.save()
    }

    FileView {
        id: fileView
        path: root.filePath
        onLoaded: {
            try {
                root.items = root.normalize(JSON.parse(fileView.text()))
            } catch (e) {
                console.warn("TodoService: no se pudo parsear", e)
            }
        }
        onLoadFailed: error => {
            if (error !== FileViewError.FileNotFound)
                console.warn("TodoService: no se pudo cargar", error)
        }
    }
}
