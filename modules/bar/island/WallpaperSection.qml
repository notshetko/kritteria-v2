pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import qs.config
import qs.services

Column {
    id: root

    spacing: 10

    readonly property string title: WallpaperService.currentName !== ""
        ? WallpaperService.currentName
        : "Sin wallpaper"
    readonly property string kindLabel: {
        if (!WallpaperService.available)
            return "skwd-wall no disponible"
        if (WallpaperService.video)
            return WallpaperService.paused ? "video · pausado" : "video"
        if (WallpaperService.currentType === "we")
            return "wallpaper engine"
        return "estático"
    }

    component WallButton: Rectangle {
        id: btn

        required property string glyph
        required property string tip
        property bool accent: false

        signal activated()

        height: parent.height
        radius: Theme.radiusXs
        color: area.containsMouse ? Theme.hoverBackground : "transparent"

        Behavior on color { ColorAnimation { duration: 120 } }

        Text {
            anchors.centerIn: parent
            text: btn.glyph
            font.family: Config.options.appearance.iconFontFamily
            font.pixelSize: 17
            color: btn.accent ? Theme.accent : Theme.textSecondary
        }

        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: btn.activated()
        }

        ToolTip.visible: area.containsMouse
        ToolTip.text: btn.tip
        ToolTip.delay: 450
    }

    Row {
        width: parent.width
        spacing: 10

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 28
            height: 28
            radius: 9
            color: Theme.accentSoft

            Text {
                anchors.centerIn: parent
                text: "wallpaper"
                font.family: Config.options.appearance.iconFontFamily
                font.pixelSize: 16
                color: Theme.accent
            }
        }

        Column {
            width: parent.width - 38
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1

            Text {
                width: parent.width
                text: root.title
                color: Theme.textPrimary
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 11
                font.weight: Font.DemiBold
                elide: Text.ElideMiddle
            }

            Text {
                text: root.kindLabel
                color: Theme.textSecondary
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 9
            }
        }
    }

    Rectangle {
        width: parent.width
        height: 38
        radius: 14
        color: Theme.controlBackground

        Row {
            id: buttons
            anchors.fill: parent
            anchors.margins: 2
            spacing: 2

            readonly property real buttonWidth: (width - spacing * 4) / 5

            WallButton {
                width: buttons.buttonWidth
                glyph: "grid_view"
                tip: "Abrir selector"
                accent: true
                onActivated: WallpaperService.picker()
            }
            WallButton {
                width: buttons.buttonWidth
                glyph: "shuffle"
                tip: "Wallpaper aleatorio"
                onActivated: WallpaperService.random()
            }
            WallButton {
                width: buttons.buttonWidth
                glyph: "skip_previous"
                tip: "Anterior"
                onActivated: WallpaperService.prev()
            }
            WallButton {
                width: buttons.buttonWidth
                glyph: "skip_next"
                tip: "Siguiente"
                onActivated: WallpaperService.next()
            }
            WallButton {
                width: buttons.buttonWidth
                glyph: "tune"
                tip: "Mixer"
                onActivated: WallpaperService.mixer()
            }
        }
    }

    Text {
        visible: WallpaperService.lastError !== ""
        width: parent.width
        text: WallpaperService.lastError
        color: Theme.danger
        font.family: Config.options.appearance.fontFamily
        font.pixelSize: 9
        elide: Text.ElideRight
    }
}
