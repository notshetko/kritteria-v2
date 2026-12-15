pragma ComponentBehavior: Bound

import QtQuick
import qs.config
import qs.services

Rectangle {
    id: root

    width: row.implicitWidth + 16
    height: 44
    radius: 22
    color: Theme.islandExpandedBackground
    border.width: 1
    border.color: Theme.islandBorder
    z: 100

    component ToolButton: Rectangle {
        id: btn

        required property string glyph
        required property string label
        property bool accent: false

        signal activated()

        height: 34
        width: btnRow.implicitWidth + 18
        radius: 17
        color: btn.accent
            ? Theme.accent
            : (area.containsMouse ? Theme.hoverBackground : "transparent")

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
                color: btn.accent ? Theme.accentText
                    : (area.containsMouse ? Theme.textPrimary : Theme.textSecondary)
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: btn.label
                color: btn.accent ? Theme.accentText
                    : (area.containsMouse ? Theme.textPrimary : Theme.textSecondary)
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
        spacing: 4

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
