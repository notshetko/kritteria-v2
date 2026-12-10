import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import QtQuick
import qs.modules.bar

Rectangle {
    id: root

    readonly property var players: Mpris.players.values
    property string selectedPlayerId: ""
    // Keep this binding read-only. Mutating selectedPlayerId from onPlayerChanged
    // creates a feedback loop: player depends on selectedPlayerId and selecting
    // a fallback player writes back into the same dependency.
    readonly property var player: {
        const selected = root.players.find(p => p.identity === root.selectedPlayerId)
        return selected ?? root.players.find(p => p.isPlaying) ?? root.players[0] ?? null
    }
    property var visualizerPoints: []
    property bool pinnedOpen: false
    property bool glanceVisible: hover.hovered
    readonly property bool expanded: pinnedOpen
    readonly property var activities: {
        const list = []
        if (root.player && ((root.player.trackTitle ?? "") !== "" || root.player.isPlaying))
            list.push({ id: "media", icon: "music_note", title: root.player.trackTitle || root.player.identity || "Reproductor" })
        if (root.recording)
            list.push({ id: "recording", icon: "fiber_manual_record", title: "Grabación de pantalla" })
        return list
    }
    property string selectedActivity: ""
    readonly property bool recording: recorderCheck.exitCode === 0

    implicitWidth: pinnedOpen ? Math.max(300, detailRow.implicitWidth + 32) : glanceVisible ? 286 : 154
    implicitHeight: pinnedOpen ? 180 : glanceVisible ? 76 : 40
    radius: pinnedOpen ? 24 : height / 2
    color: pinnedOpen ? "#20202d" : glanceVisible ? "#1d1d28" : "#181821"
    border.width: 1
    border.color: pinnedOpen ? "#55556b" : glanceVisible ? "#424251" : "#343441"
    clip: true

    Behavior on implicitWidth {
        NumberAnimation { duration: 300; easing.type: Easing.OutCubic }
    }
    Behavior on implicitHeight {
        NumberAnimation { duration: 300; easing.type: Easing.OutCubic }
    }
    Behavior on color { ColorAnimation { duration: 180 } }

    HoverHandler { id: hover }

    Process {
        id: cava
        command: ["cava", "-p", Quickshell.env("HOME") + "/.config/quickshell/kritteria-v2/cava.conf"]
        running: root.player?.isPlaying ?? false
        stdout: SplitParser {
            onRead: line => {
                root.visualizerPoints = line.split(";").map(v => parseFloat(v)).filter(v => !isNaN(v))
            }
        }
        onRunningChanged: if (!running) root.visualizerPoints = []
    }

    Process {
        id: recorderCheck
        command: ["pgrep", "-x", "wf-recorder"]
        running: true
    }
    Timer {
        interval: 1500
        repeat: true
        running: true
        onTriggered: recorderCheck.running = true
    }

    MouseArea {
        anchors.fill: parent
        z: 0
        acceptedButtons: Qt.LeftButton
        onClicked: root.pinnedOpen = !root.pinnedOpen
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Row {
        anchors.centerIn: parent
        spacing: 8
        visible: !root.glanceVisible && !root.pinnedOpen
        z: 1
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(clock.date, "ddd, dd/MM")
            color: "#c7c7d4"
            font.pixelSize: 11
        }
        Rectangle { width: 1; height: 18; anchors.verticalCenter: parent.verticalCenter; color: "#454554" }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(clock.date, "hh:mm")
            color: "#f4f3fa"
            font.pixelSize: 13
            font.bold: true
        }
        Text {
            visible: root.activities.length > 0
            anchors.verticalCenter: parent.verticalCenter
            text: root.activities[0]?.icon ?? ""
            font.family: "Material Symbols Rounded"
            font.pixelSize: 17
            color: root.recording ? "#f38ba8" : "#cba6f7"
        }
    }

    Row {
        id: glanceRow
        anchors.fill: parent
        anchors.leftMargin: 14
        anchors.rightMargin: 14
        spacing: 9
        visible: root.glanceVisible && !root.pinnedOpen
        z: 1

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(clock.date, "hh:mm")
            color: "#f4f3fa"
            font.pixelSize: 13
            font.bold: true
        }
        Rectangle { width: 1; height: 22; anchors.verticalCenter: parent.verticalCenter; color: "#454554" }
        Repeater {
            model: root.activities
            delegate: IslandActivity {
                required property var modelData
                anchors.verticalCenter: parent.verticalCenter
                icon: modelData.icon
                title: modelData.title
                onActivated: {
                    root.selectedActivity = modelData.id
                    root.pinnedOpen = true
                }
            }
        }
        Text {
            visible: root.activities.length === 0
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(clock.date, "ddd, dd MMMM yyyy")
            color: "#c7c7d4"
            font.pixelSize: 12
        }
    }

    Column {
        id: detailColumn
        anchors.fill: parent
        anchors.margins: 12
        spacing: 8
        visible: root.pinnedOpen
        z: 1

        Row {
            id: detailRow
            width: parent.width
            height: 28
            spacing: 7
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.selectedActivity === "recording" ? "fiber_manual_record"
                    : root.selectedActivity === "media" ? "music_note" : "schedule"
                font.family: "Material Symbols Rounded"
                font.pixelSize: 18
                color: root.selectedActivity === "recording" ? "#f38ba8" : "#cba6f7"
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.selectedActivity === "recording" ? "Grabación activa"
                    : root.selectedActivity === "media" ? (root.player?.trackTitle ?? "Reproduciendo")
                    : Qt.formatDateTime(clock.date, "dddd, dd MMMM")
                width: parent.width - 90
                elide: Text.ElideRight
                color: "#f4f3fa"
                font.pixelSize: 12
                font.bold: true
            }
            Item { width: 1; height: 1 }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: Qt.formatDateTime(clock.date, "hh:mm")
                color: "#a6adc8"
                font.pixelSize: 11
            }
        }

        Rectangle { width: parent.width; height: 1; color: "#373744" }

        Row {
            width: parent.width
            height: 74
            spacing: 10

            Image {
                visible: root.selectedActivity === "media" && root.player !== null
                width: 66
                height: 66
                anchors.verticalCenter: parent.verticalCenter
                source: root.player?.trackArtUrl ?? ""
                sourceSize.width: 132
                sourceSize.height: 132
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
            Column {
                visible: root.selectedActivity === "media" && root.player !== null
                width: parent.width - 136
                anchors.verticalCenter: parent.verticalCenter
                spacing: 3
                Text {
                    width: parent.width
                    text: root.player?.trackTitle ?? ""
                    color: "#f4f3fa"
                    font.pixelSize: 12
                    font.bold: true
                    elide: Text.ElideRight
                }
                Text {
                    width: parent.width
                    text: [root.player?.trackArtist ?? "", root.player?.identity ?? ""].filter(v => v !== "").join(" · ")
                    color: "#a6adc8"
                    font.pixelSize: 10
                    elide: Text.ElideRight
                }
                Row {
                    spacing: 2
                    visible: root.player?.isPlaying ?? false
                    Repeater {
                        model: 14
                        Rectangle {
                            required property int index
                            width: 3
                            height: root.visualizerPoints.length > 0
                                ? Math.max(3, (root.visualizerPoints[index] ?? 0) / 1000 * 24) : 3
                            radius: 1.5
                            color: "#cba6f7"
                            Behavior on height { NumberAnimation { duration: 90; easing.type: Easing.OutCubic } }
                        }
                    }
                }
                Row {
                    spacing: 5
                    Repeater {
                        model: root.players
                        delegate: Rectangle {
                            required property var modelData
                            width: 6
                            height: 6
                            radius: 3
                            color: modelData === root.player ? "#cba6f7" : "#626276"
                            MouseArea {
                                anchors.fill: parent
                                anchors.margins: -5
                                acceptedButtons: Qt.LeftButton
                                onClicked: root.selectedPlayerId = modelData.identity
                            }
                        }
                    }
                    Text {
                        visible: root.players.length > 1
                        text: "cambiar reproductor"
                        color: "#85859a"
                        font.pixelSize: 9
                    }
                }
            }
            Text {
                visible: root.selectedActivity === "media" && root.player !== null
                anchors.verticalCenter: parent.verticalCenter
                text: "skip_previous"
                font.family: "Material Symbols Rounded"
                font.pixelSize: 19
                color: root.player?.canGoPrevious ? "#f4f3fa" : "#5c5c6e"
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -6
                    acceptedButtons: Qt.LeftButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.player?.previous()
                }
            }
            Text {
                visible: root.selectedActivity === "media" && root.player !== null
                anchors.verticalCenter: parent.verticalCenter
                text: root.player?.isPlaying ? "pause" : "play_arrow"
                font.family: "Material Symbols Rounded"
                font.pixelSize: 21
                color: "#f4f3fa"
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -6
                    acceptedButtons: Qt.LeftButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.player?.togglePlaying()
                }
            }
            Text {
                visible: root.selectedActivity === "media" && root.player !== null
                anchors.verticalCenter: parent.verticalCenter
                text: "skip_next"
                font.family: "Material Symbols Rounded"
                font.pixelSize: 19
                color: root.player?.canGoNext ? "#f4f3fa" : "#5c5c6e"
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -6
                    acceptedButtons: Qt.LeftButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.player?.next()
                }
            }

            Column {
                visible: root.selectedActivity === "recording"
                anchors.verticalCenter: parent.verticalCenter
                spacing: 6
                Text { text: "wf-recorder está grabando"; color: "#f4f3fa"; font.pixelSize: 12; font.bold: true }
                Text { text: "Clic en detener para finalizar"; color: "#a6adc8"; font.pixelSize: 10 }
            }
            Rectangle {
                visible: root.selectedActivity === "recording"
                anchors.verticalCenter: parent.verticalCenter
                width: 42
                height: 42
                radius: 21
                color: "#492732"
                Text { anchors.centerIn: parent; text: "stop"; font.family: "Material Symbols Rounded"; font.pixelSize: 21; color: "#f38ba8" }
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Quickshell.execDetached(["pkill", "-x", "wf-recorder"])
                }
            }

            Column {
                visible: root.selectedActivity === "" || (root.selectedActivity === "media" && root.player === null)
                anchors.verticalCenter: parent.verticalCenter
                Text { text: Qt.formatDateTime(clock.date, "dddd"); color: "#c7c7d4"; font.pixelSize: 12 }
                Text { text: Qt.formatDateTime(clock.date, "dd MMMM yyyy"); color: "#85859a"; font.pixelSize: 10 }
            }
        }

        Row {
            spacing: 6
            Repeater {
                model: root.activities
                delegate: IslandActivity {
                    required property var modelData
                    icon: modelData.icon
                    title: modelData.title
                    onActivated: root.selectedActivity = modelData.id
                }
            }
            Text {
                visible: root.activities.length === 0
                text: "Pasa el cursor para ver actividades · clic para fijar"
                color: "#85859a"
                font.pixelSize: 9
            }
        }
    }

    onActivitiesChanged: {
        if (!root.activities.some(activity => activity.id === root.selectedActivity))
            root.selectedActivity = root.activities[0]?.id ?? ""
    }
}
