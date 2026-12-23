pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Quickshell.Services.Pipewire
import qs.config
import qs.services

// Mezclador de audio por aplicación para el panel de sonido de la isla.
Column {
    id: root

    readonly property var items: AudioService.outputAppNodes

    spacing: 6

    Text {
        width: parent.width
        text: "Mezclador de aplicaciones"
        color: Theme.glassTextSecondary
        font.family: Config.options.appearance.fontFamily
        font.pixelSize: 10
        font.weight: Font.DemiBold
    }

    Text {
        visible: root.items.length === 0
        width: parent.width
        text: "No hay aplicaciones reproduciendo audio"
        color: Theme.glassTextMuted
        font.family: Config.options.appearance.fontFamily
        font.pixelSize: 10
    }

    Repeater {
        model: root.items

        Item {
            id: row
            required property var modelData
            readonly property var node: modelData
            readonly property var audio: node?.audio ?? null

            width: root.width
            height: 36

            PwObjectTracker {
                objects: [row.node]
            }

            Text {
                id: muteBtn
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: 26
                horizontalAlignment: Text.AlignHCenter
                text: row.audio?.muted ? "volume_off" : "volume_up"
                font.family: Config.options.appearance.iconFontFamily
                font.pixelSize: 17
                color: row.audio?.muted ? Theme.dangerGlass : Theme.mint

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -4
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (row.audio)
                            row.audio.muted = !row.audio.muted
                    }
                }
            }

            Column {
                anchors.left: muteBtn.right
                anchors.leftMargin: 6
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 1

                Row {
                    width: parent.width
                    spacing: 6
                    Text {
                        width: parent.width - pct.width - 6
                        text: AudioService.appNodeName(row.node)
                        color: Theme.glassText
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 10
                        elide: Text.ElideRight
                    }
                    Text {
                        id: pct
                        text: Math.round((row.audio?.volume ?? 0) * 100) + "%"
                        color: Theme.glassTextMuted
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 9
                    }
                }

                Slider {
                    id: appSlider
                    width: parent.width
                    height: 18
                    from: 0
                    to: 1
                    value: row.audio?.volume ?? 0
                    onMoved: {
                        if (row.audio)
                            row.audio.volume = appSlider.value
                    }

                    background: Rectangle {
                        x: appSlider.leftPadding
                        y: appSlider.topPadding + appSlider.availableHeight / 2 - height / 2
                        width: appSlider.availableWidth
                        height: 5
                        radius: 3
                        color: Qt.rgba(1, 1, 1, 0.12)

                        Rectangle {
                            width: appSlider.visualPosition * parent.width
                            height: parent.height
                            radius: 3
                            color: Theme.mint
                        }
                    }

                    handle: Rectangle {
                        x: appSlider.leftPadding + appSlider.visualPosition * (appSlider.availableWidth - width)
                        y: appSlider.topPadding + appSlider.availableHeight / 2 - height / 2
                        width: 12
                        height: 12
                        radius: 6
                        color: Theme.mint
                        border.width: 2
                        border.color: Qt.rgba(0.03, 0.12, 0.14, 0.55)
                    }
                }
            }
        }
    }
}
