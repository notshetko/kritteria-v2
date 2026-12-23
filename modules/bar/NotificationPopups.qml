pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.config
import qs.services

// Notificaciones emergentes desde el centro superior (debajo de la isla).
PanelWindow {
    id: win

    required property var monitor
    readonly property bool focusedMonitor: Hyprland.focusedMonitor?.name === monitor?.name
    readonly property bool hasPopups: NotificationService.popups.length > 0 && Config.options.notifications.popups

    screen: monitor
    visible: win.hasPopups && focusedMonitor
    color: "transparent"
    anchors.top: true
    margins.top: 50
    implicitWidth: 390
    implicitHeight: stack.height

    WlrLayershell.namespace: "kritteria:notifications"
    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Ignore
    mask: Region { item: stack }

    Column {
        id: stack
        width: 390
        spacing: 8

        Repeater {
            model: NotificationService.popups

            Rectangle {
                id: card
                required property var modelData
                readonly property var notif: modelData?.notification ?? null
                readonly property string appName: notif?.appName || "Notificación"
                readonly property string summary: notif?.summary || notif?.appName || "Notificación"
                readonly property string body: notif?.body || ""
                readonly property color accent: NotificationService.urgencyColor(notif)

                property real now: Date.now()
                readonly property real progress: Math.max(0, Math.min(1,
                    1 - (card.now - (modelData?.createdAt ?? card.now)) / NotificationService.popupDuration))

                width: stack.width
                height: content.implicitHeight + 22
                radius: 18
                color: Theme.glass
                border.width: 1
                border.color: Theme.glassBorderStrong
                clip: true

                Timer {
                    interval: 80
                    repeat: true
                    running: true
                    onTriggered: card.now = Date.now()
                }

                Rectangle {
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    width: 3
                    color: card.accent
                }

                Row {
                    id: content
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 11
                    anchors.leftMargin: 14
                    spacing: 10

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 34
                        height: 34
                        radius: 11
                        color: Theme.mintSoft
                        Text {
                            anchors.centerIn: parent
                            text: "notifications"
                            font.family: Config.options.appearance.iconFontFamily
                            font.pixelSize: 18
                            color: card.accent
                        }
                    }

                    Column {
                        width: parent.width - 34 - closeBtn.width - 20
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2

                        Row {
                            width: parent.width
                            spacing: 6
                            Text {
                                width: parent.width - timeText.width - 6
                                text: card.summary
                                color: Theme.glassText
                                font.family: Config.options.appearance.fontFamily
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                                elide: Text.ElideRight
                            }
                            Text {
                                id: timeText
                                text: "ahora"
                                color: Theme.glassTextMuted
                                font.family: Config.options.appearance.fontFamily
                                font.pixelSize: 9
                            }
                        }
                        Text {
                            width: parent.width
                            visible: card.body !== ""
                            text: card.body
                            color: Theme.glassTextSecondary
                            font.family: Config.options.appearance.fontFamily
                            font.pixelSize: 10
                            maximumLineCount: 2
                            elide: Text.ElideRight
                            wrapMode: Text.Wrap
                        }
                        Text {
                            width: parent.width
                            text: card.appName
                            color: Theme.glassTextMuted
                            font.family: Config.options.appearance.fontFamily
                            font.pixelSize: 8
                        }
                    }

                    Rectangle {
                        id: closeBtn
                        anchors.verticalCenter: parent.verticalCenter
                        width: 24
                        height: 24
                        radius: 8
                        color: closeArea.containsMouse ? Theme.glassCardHover : "transparent"
                        Text {
                            anchors.centerIn: parent
                            text: "close"
                            font.family: Config.options.appearance.iconFontFamily
                            font.pixelSize: 14
                            color: Theme.glassTextSecondary
                        }
                        MouseArea {
                            id: closeArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: NotificationService.closePopup(card.modelData)
                        }
                    }
                }

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: 2
                    color: Qt.rgba(1, 1, 1, 0.08)

                    Rectangle {
                        width: parent.width * card.progress
                        height: parent.height
                        color: card.accent
                    }
                }
            }
        }
    }
}
