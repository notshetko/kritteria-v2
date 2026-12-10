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
    property bool pinnedOpen: false
    readonly property bool expanded: pinnedOpen || hover.hovered

    implicitWidth: expanded ? expandedRow.implicitWidth + 30 : 154
    implicitHeight: 40
    radius: height / 2
    color: expanded ? "#20202d" : "#181821"
    border.width: 1
    border.color: expanded ? "#48485e" : "#343441"
    clip: true

    Behavior on implicitWidth {
        NumberAnimation { duration: 300; easing.type: Easing.OutCubic }
    }
    Behavior on color {
        ColorAnimation { duration: 180 }
    }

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

    // Compact state: the clock and a subtle live-media cue. Hover or click to expand.
    Row {
        id: compactRow
        anchors.centerIn: parent
        spacing: 8
        visible: !root.expanded
        opacity: visible ? 1 : 0

        SystemClock {
            id: clock
            precision: SystemClock.Minutes
        }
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
        Image {
            visible: root.player !== null
            width: 22
            height: 22
            anchors.verticalCenter: parent.verticalCenter
            source: root.player?.trackArtUrl ?? ""
            sourceSize.width: 44
            sourceSize.height: 44
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }
        Text {
            visible: root.player === null
            anchors.verticalCenter: parent.verticalCenter
            text: "expand_more"
            font.family: "Material Symbols Rounded"
            font.pixelSize: 16
            color: "#85859a"
        }
    }

    Row {
        id: expandedRow
        anchors.centerIn: parent
        spacing: 9
        visible: root.expanded
        opacity: visible ? 1 : 0

        Image {
            visible: root.player !== null
            width: 30
            height: 30
            anchors.verticalCenter: parent.verticalCenter
            source: root.player?.trackArtUrl ?? ""
            sourceSize.width: 60
            sourceSize.height: 60
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }
        Column {
            visible: root.player !== null
            width: 132
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1
            Text {
                width: parent.width
                text: root.player?.trackTitle ?? ""
                color: "#f4f3fa"
                font.pixelSize: 11
                font.bold: true
                elide: Text.ElideRight
            }
            Text {
                width: parent.width
                text: root.player?.trackArtist ?? ""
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
            font.pixelSize: 19
            color: "#f4f3fa"
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.player?.togglePlaying() }
        }
        Text {
            visible: root.player !== null
            anchors.verticalCenter: parent.verticalCenter
            text: "skip_next"
            font.family: "Material Symbols Rounded"
            font.pixelSize: 19
            color: "#f4f3fa"
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.player?.next() }
        }
        Row {
            visible: root.player !== null && root.player.isPlaying
            spacing: 2
            anchors.verticalCenter: parent.verticalCenter
            Repeater {
                model: 12
                Rectangle {
                    required property int index
                    width: 2
                    height: root.visualizerPoints.length > 0
                        ? Math.max(3, (root.visualizerPoints[index] ?? 0) / 1000 * 20) : 3
                    radius: 1
                    color: "#cba6f7"
                    Behavior on height { NumberAnimation { duration: 90 } }
                }
            }
        }
        Text {
            visible: root.player === null
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDateTime(clock.date, "ddd, dd/MM · hh:mm")
            color: "#f4f3fa"
            font.pixelSize: 12
        }
    }

    MouseArea {
        anchors.fill: parent
        z: -1
        acceptedButtons: Qt.LeftButton
        onClicked: root.pinnedOpen = !root.pinnedOpen
    }
}
