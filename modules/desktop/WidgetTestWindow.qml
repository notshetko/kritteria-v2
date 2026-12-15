pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.config
import qs.services
import qs.modules.desktop

FloatingWindow {
    id: win

    title: "Kritteria Widgets Test"
    implicitWidth: 960
    implicitHeight: 560
    color: Theme.background

    Component.onCompleted: CavaService.forceActive = true
    Component.onDestruction: CavaService.forceActive = false

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.surfaceContainerLow }
            GradientStop { position: 1.0; color: Theme.background }
        }
    }

    Item {
        id: toolbar
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 52

        Rectangle {
            anchors.fill: parent
            color: Theme.islandExpandedBackground
            border.width: 1
            border.color: Theme.islandBorder
        }

        Row {
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Kritteria · Widgets (prueba)"
                color: Theme.textPrimary
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: DesktopWidgets.locked ? "· bloqueado" : "· editando"
                color: DesktopWidgets.locked ? Theme.textMuted : Theme.accent
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 10
            }
        }

        Row {
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            component ToolButton: Rectangle {
                required property string label
                required property string glyph
                signal activated()
                width: buttonRow.implicitWidth
                height: 30
                radius: 10
                color: btnArea.containsMouse ? Theme.hoverBackground : Theme.controlBackground
                Behavior on color { ColorAnimation { duration: 120 } }
                Row {
                    id: buttonRow
                    anchors.centerIn: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 6
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: parent.parent.glyph
                        font.family: Config.options.appearance.iconFontFamily
                        font.pixelSize: 16
                        color: Theme.textSecondary
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: parent.parent.label
                        color: Theme.textSecondary
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 10
                    }
                }
                MouseArea {
                    id: btnArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: parent.activated()
                }
            }

            ToolButton {
                glyph: "add"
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
                glyph: DesktopWidgets.locked ? "lock" : "lock_open"
                label: DesktopWidgets.locked ? "Editar" : "Bloquear"
                onActivated: DesktopWidgets.toggleLock()
            }
            ToolButton {
                glyph: "delete"
                label: "Quitar"
                onActivated: DesktopWidgets.removeLast()
            }
        }
    }

    Item {
        anchors.top: toolbar.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom

        DesktopWidgetCanvas {
            anchors.fill: parent
            anchors.margins: 20
        }
    }

    Text {
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottomMargin: 10
        text: "Arrastra para mover · clic derecho en un widget para cambiar de modo"
        color: Theme.textMuted
        font.family: Config.options.appearance.fontFamily
        font.pixelSize: 10
    }
}
