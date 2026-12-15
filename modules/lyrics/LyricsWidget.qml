pragma ComponentBehavior: Bound

import QtQuick
import qs.config
import qs.services

Item {
    id: root

    property var config: ({})
    property bool editing: false
    clip: true

    readonly property var service: LyricsService
    readonly property string header: {
        if (LyricsService.demoMode)
            return "Bohemian Rhapsody — Queen"
        const p = LyricsService.player
        if (!p)
            return "Sin reproducción"
        const title = (p.trackTitle ?? "").trim()
        const artist = (p.trackArtist ?? "").trim()
        if (!title)
            return p.identity ?? "Reproductor"
        return artist ? title + " — " + artist : title
    }

    function cycleMode() {
        LyricsService.reload()
    }

    Column {
        anchors.fill: parent
        anchors.margins: 4
        spacing: 5

        Row {
            width: parent.width
            height: 16
            spacing: 6

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "lyrics"
                font.family: Config.options.appearance.iconFontFamily
                font.pixelSize: 13
                color: Theme.accent
            }

            Text {
                width: parent.width - 24
                anchors.verticalCenter: parent.verticalCenter
                text: root.header
                elide: Text.ElideRight
                maximumLineCount: 1
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 10
                color: Theme.textSecondary
                opacity: 0.65
            }
        }

        Item {
            width: parent.width
            height: parent.height - 20
            clip: true

            Column {
                visible: root.service.synced
                width: parent.width
                anchors.verticalCenter: parent.verticalCenter
                spacing: 5

                Repeater {
                    model: 5

                    delegate: Text {
                        required property int index

                        readonly property int lineIdx: root.service.activeIndex - 2 + index
                        readonly property int dist: root.service.activeIndex < 0 ? 99 : Math.abs(lineIdx - root.service.activeIndex)

                        width: parent.width
                        horizontalAlignment: Text.AlignLeft
                        wrapMode: Text.WordWrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                        text: root.service.lineAt(lineIdx)
                        color: Theme.textPrimary
                        opacity: dist === 0 ? 1.0 : dist === 1 ? 0.5 : dist === 2 ? 0.22 : 0.0
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: dist === 0
                            ? Math.max(12, Math.min(18, root.height * 0.12))
                            : Math.max(9, Math.min(12, root.height * 0.075))
                        font.weight: dist === 0 ? Font.DemiBold : Font.Normal
                        Behavior on opacity { NumberAnimation { duration: 180 } }
                    }
                }
            }

            Text {
                visible: !root.service.synced
                width: parent.width
                anchors.verticalCenter: parent.verticalCenter
                wrapMode: Text.WordWrap
                maximumLineCount: 6
                elide: Text.ElideRight
                text: {
                    switch (root.service.status) {
                    case "loading": return "Buscando letra…"
                    case "no_info": return "Sin metadatos de la pista"
                    case "not_found": return "Letra no encontrada"
                    case "ok": return root.service.plain
                    default: return "Sin reproducción"
                    }
                }
                color: Theme.surfaceText
                opacity: 0.55
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: Math.max(10, Math.min(14, root.height * 0.085))
            }
        }
    }
}
