pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Services.SystemTray
import qs.config
import qs.services

// Bandeja del sistema: iconos SNI arriba, accesos rápidos debajo y avisos recientes.
PanelWindow {
    id: win

    required property var monitor
    readonly property bool focusedMonitor: Hyprland.focusedMonitor?.name === monitor?.name
    readonly property var trayItems: SystemTray.items.values

    screen: monitor
    visible: UiState.trayOpen && focusedMonitor
    color: "transparent"

    WlrLayershell.namespace: "kritteria:tray"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    mask: Region {
        x: 0
        y: 0
        width: win.visible ? win.width : 0
        height: win.visible ? win.height : 0
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        onClicked: UiState.closeTray()
    }

    Rectangle {
        id: panel
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 52
        anchors.rightMargin: 16
        width: 392
        height: content.implicitHeight + 28
        radius: 22
        color: Theme.glass
        border.width: 1
        border.color: Theme.glassBorderStrong

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onWheel: wheel => wheel.accepted = true
        }

        Column {
            id: content
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 14
            spacing: 11

            Row {
                width: parent.width
                spacing: 8

                Rectangle {
                    width: 28
                    height: 28
                    radius: 9
                    color: Theme.mintSoft
                    Text {
                        anchors.centerIn: parent
                        text: "qr_code_2"
                        font.family: Config.options.appearance.iconFontFamily
                        font.pixelSize: 17
                        color: Theme.mint
                    }
                }
                Column {
                    width: parent.width - 70
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 0
                    Text {
                        text: "Bandeja del sistema"
                        color: Theme.glassText
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                    }
                    Text {
                        text: win.trayItems.length + (win.trayItems.length === 1 ? " icono activo" : " iconos activos")
                        color: Theme.glassTextMuted
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 9
                    }
                }
                Rectangle {
                    width: 26
                    height: 26
                    radius: 9
                    color: closeArea.containsMouse ? Theme.glassCardHover : "transparent"
                    Text {
                        anchors.centerIn: parent
                        text: "close"
                        font.family: Config.options.appearance.iconFontFamily
                        font.pixelSize: 16
                        color: Theme.glassTextSecondary
                    }
                    MouseArea {
                        id: closeArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: UiState.closeTray()
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 56
                radius: 15
                color: Theme.glassCard
                border.width: 1
                border.color: Theme.glassBorder

                Text {
                    visible: win.trayItems.length === 0
                    anchors.centerIn: parent
                    text: "No hay iconos de bandeja en segundo plano"
                    color: Theme.glassTextMuted
                    font.family: Config.options.appearance.fontFamily
                    font.pixelSize: 10
                }

                Row {
                    anchors.centerIn: parent
                    visible: win.trayItems.length > 0
                    spacing: 4

                    Repeater {
                        model: win.trayItems.slice(0, 8)

                        Rectangle {
                            id: trayBtn
                            required property var modelData
                            readonly property string iconText: String(trayBtn.modelData?.icon ?? "")

                            width: 36
                            height: 36
                            radius: 11
                            color: trayArea.containsMouse ? Theme.glassCardHover : "transparent"

                            Image {
                                anchors.centerIn: parent
                                width: 22
                                height: 22
                                visible: trayBtn.iconText !== ""
                                source: trayBtn.iconText !== "" && !trayBtn.iconText.startsWith("image://")
                                    ? (trayBtn.iconText.startsWith("/") ? "file://" + trayBtn.iconText : trayBtn.iconText)
                                    : trayBtn.iconText
                                sourceSize.width: 48
                                sourceSize.height: 48
                                fillMode: Image.PreserveAspectFit
                                smooth: true
                            }
                            Text {
                                anchors.centerIn: parent
                                visible: trayBtn.iconText === ""
                                text: "widgets"
                                font.family: Config.options.appearance.iconFontFamily
                                font.pixelSize: 18
                                color: Theme.glassTextSecondary
                            }

                            MouseArea {
                                id: trayArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                onClicked: mouse => {
                                    if (mouse.button === Qt.LeftButton)
                                        trayBtn.modelData?.activate()
                                    else
                                        trayBtn.modelData?.secondaryActivate()
                                }
                                ToolTip.visible: trayArea.containsMouse
                                ToolTip.text: trayBtn.modelData?.tooltipTitle || trayBtn.modelData?.title || trayBtn.modelData?.id || "Icono de bandeja"
                                ToolTip.delay: 400
                            }
                        }
                    }
                }
            }

            Text {
                text: "Accesos rápidos"
                color: Theme.glassTextSecondary
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 10
                font.weight: Font.DemiBold
            }

            Grid {
                id: quickGrid
                width: parent.width
                columns: 4
                spacing: 7

                component QuickAction: Rectangle {
                    id: action
                    required property string glyph
                    required property string label
                    property bool alert: false
                    signal triggered()

                    width: (quickGrid.width - quickGrid.spacing * 3) / 4
                    height: 56
                    radius: 14
                    color: actionArea.containsMouse ? Theme.glassCardHover : Theme.glassCard
                    border.width: 1
                    border.color: Theme.glassBorder

                    Behavior on color { ColorAnimation { duration: 120 } }

                    Column {
                        anchors.centerIn: parent
                        spacing: 3
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: action.glyph
                            font.family: Config.options.appearance.iconFontFamily
                            font.pixelSize: 19
                            color: action.alert ? Theme.dangerGlass : Theme.mint
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: action.label
                            color: Theme.glassTextSecondary
                            font.family: Config.options.appearance.fontFamily
                            font.pixelSize: 8
                        }
                    }

                    MouseArea {
                        id: actionArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: action.triggered()
                    }
                }

                QuickAction {
                    glyph: "screenshot_region"
                    label: "Captura"
                    onTriggered: {
                        UiState.closeTray()
                        ScreenshotService.start()
                    }
                }
                QuickAction {
                    glyph: "lock"
                    label: "Bloquear"
                    onTriggered: {
                        UiState.closeTray()
                        LockState.lock()
                    }
                }
                QuickAction {
                    glyph: "grid_view"
                    label: "Overview"
                    onTriggered: {
                        UiState.closeTray()
                        OverviewState.show()
                    }
                }
                QuickAction {
                    glyph: "settings"
                    label: "Ajustes"
                    onTriggered: UiState.openSettings()
                }
                QuickAction {
                    glyph: AudioService.muted ? "volume_off" : "volume_up"
                    label: "Silenciar"
                    onTriggered: {
                        AudioService.toggleMute()
                        ToastService.show(AudioService.muted ? "Audio silenciado" : "Audio activado", AudioService.icon)
                    }
                }
                QuickAction {
                    glyph: "restart_alt"
                    label: "Recargar"
                    onTriggered: {
                        Quickshell.execDetached(["hyprctl", "reload"])
                        Quickshell.reload(true)
                    }
                }
                QuickAction {
                    glyph: "swap_horiz"
                    label: "Shell"
                    onTriggered: {
                        UiState.closeTray()
                        Quickshell.execDetached(["bash", Quickshell.shellPath("scripts/switch-shell.sh")])
                    }
                }
                QuickAction {
                    glyph: "logout"
                    label: "Sesión"
                    alert: true
                    onTriggered: {
                        UiState.closeTray()
                        Quickshell.execDetached(["wlogout"])
                    }
                }
            }

            Rectangle {
                visible: NotificationService.notifications.length > 0
                width: parent.width
                height: 1
                color: Theme.glassBorder
            }

            Row {
                visible: NotificationService.notifications.length > 0
                width: parent.width
                spacing: 6
                Text {
                    width: parent.width - clearNotif.width - 6
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Notificaciones recientes (" + NotificationService.notifications.length + ")"
                    color: Theme.glassTextSecondary
                    font.family: Config.options.appearance.fontFamily
                    font.pixelSize: 10
                    font.weight: Font.DemiBold
                }
                Rectangle {
                    id: clearNotif
                    width: clearNotifText.implicitWidth + 14
                    height: 22
                    radius: 8
                    color: clearNotifArea.containsMouse ? Theme.glassCardHover : Theme.glassCard
                    Text {
                        id: clearNotifText
                        anchors.centerIn: parent
                        text: "Limpiar"
                        color: Theme.glassTextSecondary
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 9
                    }
                    MouseArea {
                        id: clearNotifArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            NotificationService.dismissAll()
                            ToastService.show("Notificaciones descartadas", "notifications_off")
                        }
                    }
                }
            }

            Column {
                visible: NotificationService.notifications.length > 0
                width: parent.width
                spacing: 6

                Repeater {
                    model: NotificationService.notifications.slice(0, 2)
                    delegate: Rectangle {
                        id: notifRow
                        required property var modelData
                        width: parent.width
                        height: 42
                        radius: 12
                        color: Theme.glassCard

                        Rectangle {
                            anchors.left: parent.left
                            anchors.leftMargin: 9
                            anchors.verticalCenter: parent.verticalCenter
                            width: 20
                            height: 20
                            radius: 7
                            color: NotificationService.urgencyColor(notifRow.modelData)
                            opacity: 0.25
                        }
                        Text {
                            anchors.left: parent.left
                            anchors.leftMargin: 12
                            anchors.verticalCenter: parent.verticalCenter
                            text: "notifications"
                            font.family: Config.options.appearance.iconFontFamily
                            font.pixelSize: 14
                            color: NotificationService.urgencyColor(notifRow.modelData)
                        }
                        Column {
                            anchors.left: parent.left
                            anchors.leftMargin: 38
                            anchors.right: dismissBtn.left
                            anchors.rightMargin: 4
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 1
                            Text {
                                width: parent.width
                                text: notifRow.modelData?.summary || notifRow.modelData?.appName || "Notificación"
                                color: Theme.glassText
                                font.family: Config.options.appearance.fontFamily
                                font.pixelSize: 10
                                font.weight: Font.DemiBold
                                elide: Text.ElideRight
                            }
                            Text {
                                width: parent.width
                                text: notifRow.modelData?.body || ""
                                color: Theme.glassTextMuted
                                font.family: Config.options.appearance.fontFamily
                                font.pixelSize: 9
                                elide: Text.ElideRight
                            }
                        }
                        Rectangle {
                            id: dismissBtn
                            anchors.right: parent.right
                            anchors.rightMargin: 5
                            anchors.verticalCenter: parent.verticalCenter
                            width: 24
                            height: 24
                            radius: 8
                            color: dismissArea.containsMouse ? Theme.glassCardHover : "transparent"
                            Text {
                                anchors.centerIn: parent
                                text: "close"
                                font.family: Config.options.appearance.iconFontFamily
                                font.pixelSize: 13
                                color: Theme.glassTextMuted
                            }
                            MouseArea {
                                id: dismissArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: NotificationService.dismiss(notifRow.modelData)
                            }
                        }
                    }
                }
            }
        }
    }
}
