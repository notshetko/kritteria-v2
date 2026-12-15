pragma ComponentBehavior: Bound

import QtQuick
import qs.config
import qs.services

Rectangle {
    id: root

    width: row.implicitWidth + 20
    height: 40
    radius: 16
    color: Theme.islandBackground
    border.width: 1
    border.color: Theme.islandBorder
    z: 100

    component ToolButton: Rectangle {
        id: btn

        required property string glyph
        required property string label
        property bool accent: false

        signal activated()

        height: 30
        width: btnRow.implicitWidth + 20
        radius: 9
        color: btn.accent
            ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.9)
            : (area.containsMouse ? Theme.hoverBackground : Theme.surfaceContainerHigh)

        Behavior on color { ColorAnimation { duration: 120 } }

        Row {
            id: btnRow
            anchors.centerIn: parent
            spacing: 6

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: btn.glyph
                font.family: Config.options.appearance.iconFontFamily
                font.pixelSize: 16
                color: btn.accent ? Theme.accentText : Theme.textPrimary
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: btn.label
                color: btn.accent ? Theme.accentText : Theme.textPrimary
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 10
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
        spacing: 6

        ToolButton {
            glyph: "graphic_eq"
            label: "Visualizador"
            onActivated: DesktopWidgets.add("cavaVisualizer")
        }
        ToolButton {
            glyph: "lyrics"
            label: "Letras"
            onActivated: DesktopWidgets.add("lyrics")
        }
        ToolButton {
            glyph: "shuffle"
            label: "Modo"
            onActivated: DesktopWidgets.cycleFirstVisualizer()
        }
        ToolButton {
            glyph: "delete"
            label: "Quitar"
            onActivated: DesktopWidgets.removeLast()
        }
        ToolButton {
            glyph: "check"
            label: "Listo"
            accent: true
            onActivated: DesktopWidgets.toggleLock()
        }
    }
}
