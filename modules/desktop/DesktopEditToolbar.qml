pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.config
import qs.services

// Barra flotante del modo edición de widgets (glass navy + acento menta).
Rectangle {
    id: root

    width: row.implicitWidth + 20
    height: 50
    radius: 25
    color: Theme.glass
    border.width: 1
    border.color: Theme.glassBorderStrong
    z: 100

    component ToolButton: Rectangle {
        id: btn

        required property string glyph
        required property string label
        property bool accent: false
        property bool danger: false

        signal activated()

        height: 36
        width: btnRow.implicitWidth + 20
        radius: 18
        color: btn.accent
            ? (area.containsMouse ? Qt.lighter(Theme.mint, 1.06) : Theme.mint)
            : (area.containsMouse
                ? (btn.danger ? Qt.rgba(Theme.danger.r, Theme.danger.g, Theme.danger.b, 0.2) : Theme.glassCardHover)
                : "transparent")

        Behavior on color { ColorAnimation { duration: 120 } }

        Row {
            id: btnRow
            anchors.centerIn: parent
            spacing: 5

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: btn.glyph
                font.family: Config.options.appearance.iconFontFamily
                font.pixelSize: 16
                color: btn.accent ? Theme.mintText
                    : (btn.danger ? Theme.dangerGlass : (area.containsMouse ? Theme.mint : Theme.glassTextSecondary))
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: btn.label
                color: btn.accent ? Theme.mintText
                    : (btn.danger ? Theme.dangerGlass : (area.containsMouse ? Theme.glassText : Theme.glassTextSecondary))
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 10
                font.weight: Font.DemiBold
            }
        }

        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: btn.activated()
        }
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 3

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 28
            height: 28
            radius: 10
            color: Theme.mintSoft
            Text {
                anchors.centerIn: parent
                text: "dashboard_customize"
                font.family: Config.options.appearance.iconFontFamily
                font.pixelSize: 16
                color: Theme.mint
            }
        }

        ToolButton {
            glyph: "graphic_eq"
            label: "Visualizador"
            onActivated: {
                DesktopWidgets.add("cavaVisualizer")
                ToastService.show("Widget visualizador añadido", "graphic_eq")
            }
        }
        ToolButton {
            glyph: "lyrics"
            label: "Letras"
            onActivated: {
                DesktopWidgets.add("lyrics")
                ToastService.show("Widget Lyrica añadido", "lyrics")
            }
        }
        ToolButton {
            glyph: "add_photo_alternate"
            label: "Imagen / GIF"
            onActivated: {
                DesktopWidgets.add("imageWidget")
                ToastService.show("Widget de imagen añadido · clic para elegir imagen", "image")
            }
        }
        ToolButton {
            glyph: "monitor_heart"
            label: "Sistema"
            onActivated: {
                DesktopWidgets.add("systemGauge")
                ToastService.show("Widget de sistema añadido", "monitor_heart")
            }
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 1
            height: 22
            color: Theme.glassBorder
        }

        ToolButton {
            glyph: "shuffle"
            label: "Modo"
            onActivated: DesktopWidgets.cycleFirstVisualizer()
        }
        ToolButton {
            glyph: "delete"
            label: "Quitar"
            danger: true
            onActivated: {
                DesktopWidgets.removeLast()
                ToastService.show("Último widget eliminado", "delete")
            }
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 1
            height: 22
            color: Theme.glassBorder
        }

        ToolButton {
            glyph: "check"
            label: "Listo"
            accent: true
            onActivated: {
                DesktopWidgets.toggleLock()
                ToastService.show("Widgets bloqueados", "lock")
            }
        }
    }
}
