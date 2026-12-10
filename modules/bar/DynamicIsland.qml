import Quickshell
import QtQuick
import Quickshell.Services.Mpris
import Quickshell.Io

Rectangle {
    id: root

    readonly property var player: {
        const players = Mpris.players.values
        return players.find(p => p.isPlaying) ?? players[0] ?? null
    }
    property var visualizerPoints: []

    implicitWidth: islandRow.implicitWidth + 32
    implicitHeight: 40
    radius: 20
    color: "#1e1e2e"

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

    Row {
        id: islandRow
        anchors.centerIn: parent
        spacing: 10

        SystemClock {
            id: clock
            precision: SystemClock.Minutes
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(clock.date, "ddd dd/MM · hh:mm")
            color: "white"
            font.pixelSize: 13
        }

        Rectangle {
            visible: root.player !== null
            width: 1
            height: 20
            anchors.verticalCenter: parent.verticalCenter
            color: "#45475a"
        }
        Image {
            visible: root.player !== null
            width: 30
            height: 30
            anchors.verticalCenter: parent.verticalCenter
            source: root.player?.trackArtUrl ?? ""
            sourceSize.width: 60
            sourceSize.height: 60
            fillMode: Image.PreserveAspectCrop
        }
        Column {
            visible: root.player !== null
            width: 140
            anchors.verticalCenter: parent.verticalCenter
            Text {
                width: parent.width
                text: root.player?.trackArtist ?? ""
                color: "white"
                font.pixelSize: 12
                elide: Text.ElideRight
            }
            Text {
                width: parent.width
                text: root.player?.trackTitle ?? ""
                color: "#a6adc8"
                font.pixelSize: 10
                elide: Text.ElideRight
            }
        }
        Text {
            visible: root.player !== null
            anchors.verticalCenter: parent.verticalCenter
            text: root.player?.isPlaying ? "pause" : "play_arrow"
            font.family: "Material Symbols Rounded"
            font.pixelSize: 20
            color: "white"
            MouseArea { anchors.fill: parent; onClicked: root.player?.togglePlaying() }
        }
        Text {
            visible: root.player !== null
            anchors.verticalCenter: parent.verticalCenter
            text: "skip_next"
            font.family: "Material Symbols Rounded"
            font.pixelSize: 20
            color: "white"
            MouseArea { anchors.fill: parent; onClicked: root.player?.next() }
        }
        Row {
            visible: root.player !== null
            spacing: 3
            anchors.verticalCenter: parent.verticalCenter
            Repeater {
                model: 20
                Rectangle {
                    required property int index
                    width: 3
                    height: root.player?.isPlaying && root.visualizerPoints.length > 0
                        ? Math.max(3, (root.visualizerPoints[index] ?? 0) / 1000 * 24) : 3
                    radius: 1.5
                    color: "white"
                    Behavior on height { NumberAnimation { duration: 80 } }
                }
            }
        }
    }
}
