pragma ComponentBehavior: Bound

import QtQuick
import qs.config
import qs.services
import qs.modules.bar.island

Item {
    id: root

    property var player: null
    implicitHeight: 160

    readonly property bool hasPlayer: root.player !== null

    Row {
        anchors.fill: parent
        spacing: 14
        visible: root.hasPlayer

        IslandCover {
            size: 112
            radius: 18
            anchors.verticalCenter: parent.verticalCenter
            source: root.player?.trackArtUrl ?? ""
        }

        Column {
            width: parent.width - 126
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

            IslandVisualizer {
                visible: Config.options.island.showVisualizer && (root.player?.isPlaying ?? false)
                bars: Config.options.island.visualizerBars
                barWidth: 3
                barSpacing: 2
                maxBarHeight: 20
                minBarHeight: 3
                barOpacity: 0.65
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
