pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string configDir: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/kritteria-v2"
    readonly property string filePath: configDir + "/config.json"

    property alias options: adapter
    property bool ready: false

    Timer {
        id: reloadTimer
        interval: 60
        repeat: false
        onTriggered: configFile.reload()
    }

    Timer {
        id: writeTimer
        interval: 80
        repeat: false
        onTriggered: configFile.writeAdapter()
    }

    Process {
        id: ensureDirProc
        command: ["mkdir", "-p", root.configDir]
        onExited: (code) => {
            if (code === 0) {
                configFile.writeAdapter()
                root.ready = true
            }
        }
    }

    FileView {
        id: configFile
        path: root.filePath
        watchChanges: true
        onFileChanged: reloadTimer.restart()
        onAdapterUpdated: writeTimer.restart()
        onLoaded: root.ready = true
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound) {
                ensureDirProc.running = true
            } else {
                root.ready = true
            }
        }

        JsonAdapter {
            id: adapter

            property JsonObject bar: JsonObject {
                property string edge: "top" // "top", "bottom", "left", "right"
                property int thickness: 44
                property bool reserveSpace: true
                property bool hideOnFullscreen: true
                property bool floating: true
                property int workspaceCount: 6
                property list<string> specialWorkspaces: ["chat", "musica"]
                property list<string> leftModules: ["workspaces", "specialWorkspaces", "activeWindow"]
                property list<string> centerModules: ["dynamicIsland"]
                property list<string> rightModules: ["keyboard", "utilities", "clockWave", "system"]
            }

            property JsonObject appearance: JsonObject {
                property string themeFile: "" // Vacío = autodetecta colors.json de skwd-wall-v2
                property real barOpacity: 0.85
                property real pillOpacity: 0.85
                property int cornerRadius: 22
                property string fontFamily: "Sans"
                property string iconFontFamily: "Material Symbols Rounded"
                property string profile: "Kritteria"
            }

            property JsonObject island: JsonObject {
                property bool showVisualizer: true
                property int visualizerBars: 14
            }

            property JsonObject notifications: JsonObject {
                property int duration: 5000
                property bool popups: true
            }

            property JsonObject dock: JsonObject {
                property bool enabled: true
                property bool autoHide: true
                property list<string> pinnedApps: ["com.discord.libdiscord", "spotify-launcher", "steam", "kitty"]
            }

            property JsonObject desktop: JsonObject {
                property bool widgetsLocked: true
            }

            property JsonObject lock: JsonObject {
                property bool blur: true
                property bool showMedia: true
            }
        }
    }
}
