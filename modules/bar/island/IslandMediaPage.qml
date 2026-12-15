pragma ComponentBehavior: Bound

import QtQuick
import qs.config
import qs.services

Item {
    id: root

    property var player: null
    implicitHeight: 148

    readonly property bool hasPlayer: root.player !== null

    Row {
        anchors.fill: parent
        spacing: 12
        visible: root.hasPlayer

        Rectangle {
            width: 84
            height: 84
            anchors.verticalCenter: parent.verticalCenter
            radius: 14
            color: Theme.controlBackground
            clip: true

            Image {
                anchors.fill: parent
                source: root.player?.trackArtUrl ?? ""
                sourceSize.width: 168
                sourceSize.height: 168
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
        }

        Column {
            width: parent.width - 96
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            Text {
                width: parent.width
                text: root.player?.trackTitle ?? ""
                color: Theme.textPrimary
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 13
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }
            Text {
                width: parent.width
                text: [root.player?.trackArtist ?? "", root.player?.identity ?? ""].filter(v => v !== "").join(" · ")
                color: Theme.textSecondary
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 10
                elide: Text.ElideRight
            }

            Column {
                width: parent.width
                spacing: 1
                visible: LyricsService.synced && LyricsService.activeIndex >= 0

                Text {
                    width: parent.width
                    text: LyricsService.lineAt(LyricsService.activeIndex)
                    color: Theme.accent
                    font.family: Config.options.appearance.fontFamily
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                    maximumLineCount: 1
                }
                Text {
                    width: parent.width
                    readonly property string nextLine: LyricsService.lineAt(LyricsService.activeIndex + 1)
                    visible: nextLine !== ""
                    text: nextLine
                    color: Theme.textSecondary
                    opacity: 0.6
                    font.family: Config.options.appearance.fontFamily
                    font.pixelSize: 9
                    elide: Text.ElideRight
                    maximumLineCount: 1
                }
            }

            Row {
                spacing: 2
                visible: Config.options.island.showVisualizer && (root.player?.isPlaying ?? false)
                Repeater {
                    model: Config.options.island.visualizerBars
                    Rectangle {
                        required property int index
                        width: 3
                        height: CavaService.values.length > 0
                            ? Math.max(3, (CavaService.values[index] ?? 0) / 1000 * 22) : 3
                        radius: 1.5
                        color: Theme.accent
                        Behavior on height { NumberAnimation { duration: 90; easing.type: Easing.OutCubic } }
                    }
                }
            }

            Row {
                id: controls
                spacing: 16
                anchors.horizontalCenter: parent.horizontalCenter

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "skip_previous"
                    font.family: Config.options.appearance.iconFontFamily
                    font.pixelSize: 19
                    color: root.player?.canGoPrevious ? Theme.textPrimary : Theme.textMuted
                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -6
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.player?.previous()
                    }
                }
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 34
                    height: 34
                    radius: 17
                    color: Theme.accent
                    Text {
                        anchors.centerIn: parent
                        text: root.player?.isPlaying ? "pause" : "play_arrow"
                        font.family: Config.options.appearance.iconFontFamily
                        font.pixelSize: 22
                        color: Theme.accentText
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.player?.togglePlaying()
                    }
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "skip_next"
                    font.family: Config.options.appearance.iconFontFamily
                    font.pixelSize: 19
                    color: root.player?.canGoNext ? Theme.textPrimary : Theme.textMuted
                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -6
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.player?.next()
                    }
                }
            }
        }
    }

    Column {
        anchors.centerIn: parent
        spacing: 6
        visible: !root.hasPlayer
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "music_off"
            font.family: Config.options.appearance.iconFontFamily
            font.pixelSize: 28
            color: Theme.textMuted
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Sin reproducción activa"
            color: Theme.textSecondary
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 11
        }
    }
}
