pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Services.Mpris
import qs.config
import qs.services

FocusScope {
    id: root

    readonly property var players: Mpris.players.values
    readonly property var player: {
        const list = root.players || []
        return list.find(p => p.isPlaying) ?? list[0] ?? null
    }
    readonly property bool showMedia: root.player !== null && Config.options.lock.showMedia
        && (((root.player.trackTitle ?? "") !== "") || root.player.isPlaying)
    readonly property string wallpaperUrl: {
        const path = String(WallpaperService.currentPath ?? "")
        if (path === "" || WallpaperService.video)
            return ""
        const parts = path.split("/")
        return "file://" + parts.map((p, i) => i === 0 ? "" : encodeURIComponent(p)).join("/")
    }

    function updateClock() {
        const now = new Date()
        timeText.text = Qt.formatTime(now, "HH:mm")
        dateText.text = Qt.formatDate(now, "dddd, d MMMM")
    }

    // ---------- Fondo: wallpaper desenfocado + velo navy ----------
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#0b1024" }
            GradientStop { position: 0.55; color: "#101832" }
            GradientStop { position: 1.0; color: "#070b17" }
        }
    }

    Image {
        id: wallSource
        anchors.fill: parent
        source: root.wallpaperUrl
        fillMode: Image.PreserveAspectCrop
        visible: false
        asynchronous: true
    }

    MultiEffect {
        anchors.fill: parent
        visible: wallSource.status === Image.Ready
        source: wallSource
        blurEnabled: Config.options.lock.blur
        blur: 1.0
        blurMultiplier: 1.35
        saturation: -0.15
        brightness: 0.42
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(0.03, 0.05, 0.12, 0.50) }
            GradientStop { position: 0.5; color: Qt.rgba(0.04, 0.06, 0.14, 0.30) }
            GradientStop { position: 1.0; color: Qt.rgba(0.02, 0.03, 0.08, 0.72) }
        }
    }

    // Halo mint suave superior
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: -160
        width: 640
        height: 360
        radius: 180
        color: Qt.rgba(Theme.mint.r, Theme.mint.g, Theme.mint.b, 0.10)
    }

    // ---------- Marca superior ----------
    Rectangle {
        anchors.top: parent.top
        anchors.topMargin: 42
        anchors.horizontalCenter: parent.horizontalCenter
        width: brandRow.implicitWidth + 28
        height: 34
        radius: 17
        color: Theme.glass
        border.width: 1
        border.color: Theme.glassBorder

        Row {
            id: brandRow
            anchors.centerIn: parent
            spacing: 7
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 22
                height: 22
                radius: 8
                color: Theme.mint
                Text {
                    anchors.centerIn: parent
                    text: "lock"
                    font.family: Config.options.appearance.iconFontFamily
                    font.pixelSize: 13
                    color: Theme.mintText
                }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Kritteria v2 · " + LockState.userName
                color: Theme.glassText
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 10
                font.weight: Font.DemiBold
            }
        }
    }

    // ---------- Contenido central ----------
    Column {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 6
        spacing: 12

        Text {
            id: timeText
            anchors.horizontalCenter: parent.horizontalCenter
            color: Theme.glassText
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 112
            font.weight: Font.DemiBold
            font.letterSpacing: -2.5
        }

        Text {
            id: dateText
            anchors.horizontalCenter: parent.horizontalCenter
            color: Theme.glassTextSecondary
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 16
            font.weight: Font.Medium
            font.letterSpacing: 0.3
        }

        Item { width: 1; height: 14 }

        // Tarjeta de medios (si hay reproducción y está activada)
        Rectangle {
            id: mediaCard
            visible: root.showMedia
            anchors.horizontalCenter: parent.horizontalCenter
            width: 400
            height: 80
            radius: 22
            color: Theme.glass
            border.width: 1
            border.color: Theme.glassBorder

            Row {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 12

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 56
                    height: 56
                    radius: 15
                    color: Theme.mintSoft
                    clip: true

                    Image {
                        anchors.fill: parent
                        visible: (root.player?.trackArtUrl ?? "") !== ""
                        source: root.player?.trackArtUrl ?? ""
                        sourceSize.width: 160
                        sourceSize.height: 160
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }
                    Text {
                        anchors.centerIn: parent
                        visible: (root.player?.trackArtUrl ?? "") === ""
                        text: "music_note"
                        font.family: Config.options.appearance.iconFontFamily
                        font.pixelSize: 26
                        color: Theme.mint
                    }
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 56 - 12 - controls.width - 12
                    spacing: 2

                    Text {
                        width: parent.width
                        text: root.player?.trackTitle || root.player?.identity || "Reproduciendo"
                        color: Theme.glassText
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                    }
                    Text {
                        width: parent.width
                        text: [root.player?.trackArtist ?? "", root.player?.identity ?? ""].filter(v => v !== "").join(" · ")
                        color: Theme.glassTextSecondary
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 9
                        elide: Text.ElideRight
                    }
                    Text {
                        width: parent.width
                        visible: LyricsService.synced && LyricsService.activeIndex >= 0
                        text: LyricsService.lineAt(LyricsService.activeIndex)
                        color: Theme.mint
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 9
                        elide: Text.ElideRight
                    }
                }

                Row {
                    id: controls
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4

                    Rectangle {
                        width: 30
                        height: 30
                        radius: 15
                        color: prevArea.containsMouse ? Theme.glassCardHover : "transparent"
                        opacity: root.player?.canGoPrevious ? 1 : 0.4
                        Text {
                            anchors.centerIn: parent
                            text: "skip_previous"
                            font.family: Config.options.appearance.iconFontFamily
                            font.pixelSize: 20
                            color: Theme.glassText
                        }
                        MouseArea {
                            id: prevArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            enabled: !!root.player?.canGoPrevious
                            onClicked: root.player?.previous()
                        }
                    }

                    Rectangle {
                        width: 38
                        height: 38
                        radius: 19
                        color: playArea.containsMouse ? Qt.lighter(Theme.mint, 1.06) : Theme.mint
                        Text {
                            anchors.centerIn: parent
                            text: root.player?.isPlaying ? "pause" : "play_arrow"
                            font.family: Config.options.appearance.iconFontFamily
                            font.pixelSize: 22
                            color: Theme.mintText
                        }
                        MouseArea {
                            id: playArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.player?.togglePlaying()
                        }
                    }

                    Rectangle {
                        width: 30
                        height: 30
                        radius: 15
                        color: nextArea.containsMouse ? Theme.glassCardHover : "transparent"
                        opacity: root.player?.canGoNext ? 1 : 0.4
                        Text {
                            anchors.centerIn: parent
                            text: "skip_next"
                            font.family: Config.options.appearance.iconFontFamily
                            font.pixelSize: 20
                            color: Theme.glassText
                        }
                        MouseArea {
                            id: nextArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            enabled: !!root.player?.canGoNext
                            onClicked: root.player?.next()
                        }
                    }
                }
            }
        }

        Item { width: 1; height: 6 }

        // Tarjeta de contraseña
        Rectangle {
            id: card
            anchors.horizontalCenter: parent.horizontalCenter
            width: 400
            height: 56
            radius: 28
            color: Theme.glass
            border.width: 1
            border.color: LockState.failed
                ? Theme.danger
                : (passwordInput.activeFocus ? Theme.mint : Theme.glassBorderStrong)

            Behavior on border.color { ColorAnimation { duration: 140 } }

            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                width: 30
                height: 30
                radius: 15
                color: Theme.mintSoft
                Text {
                    anchors.centerIn: parent
                    text: LockState.failed ? "lock_open" : "lock"
                    font.family: Config.options.appearance.iconFontFamily
                    font.pixelSize: 16
                    color: LockState.failed ? Theme.dangerGlass : Theme.mint
                }
            }

            TextInput {
                id: passwordInput
                anchors.fill: parent
                anchors.leftMargin: 54
                anchors.rightMargin: 62
                verticalAlignment: TextInput.AlignVCenter
                echoMode: TextInput.Password
                passwordCharacter: "•"
                color: Theme.glassText
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 14
                selectionColor: Theme.mint
                selectedTextColor: Theme.mintText
                focus: true
                clip: true

                onTextChanged: {
                    if (text.length > 0)
                        LockState.failed = false
                    LockState.password = text
                }
                onAccepted: LockState.tryUnlock()
                Keys.onEscapePressed: text = ""
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: 54
                visible: passwordInput.text.length === 0
                text: "Contraseña"
                color: Theme.glassTextMuted
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 13
            }

            Rectangle {
                anchors.right: parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                width: 40
                height: 40
                radius: 20
                color: unlockArea.containsMouse ? Qt.lighter(Theme.mint, 1.08) : Theme.mint
                opacity: LockState.unlocking ? 0.7 : 1

                Behavior on color { ColorAnimation { duration: 120 } }

                Text {
                    anchors.centerIn: parent
                    text: LockState.unlocking ? "hourglass_top" : "arrow_forward"
                    font.family: Config.options.appearance.iconFontFamily
                    font.pixelSize: 20
                    color: Theme.mintText
                }

                MouseArea {
                    id: unlockArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    enabled: !LockState.unlocking
                    onClicked: LockState.tryUnlock()
                }
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 400
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            text: LockState.unlocking
                ? "Verificando contraseña…"
                : (LockState.failed
                    ? "Contraseña incorrecta. Inténtalo de nuevo."
                    : "Escribe tu contraseña y presiona Enter")
            color: LockState.failed ? Theme.dangerGlass : Theme.glassTextMuted
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 11
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 36
        text: "Kritteria v2 · Hyprland · " + LockState.userName
        color: Qt.rgba(Theme.glassTextMuted.r, Theme.glassTextMuted.g, Theme.glassTextMuted.b, 0.75)
        font.family: Config.options.appearance.fontFamily
        font.pixelSize: 9
        font.letterSpacing: 0.4
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.updateClock()
    }

    Component.onCompleted: {
        root.updateClock()
        passwordInput.forceActiveFocus()
    }

    Connections {
        target: LockState
        function onLockedChanged() {
            if (LockState.locked) {
                passwordInput.text = ""
                Qt.callLater(() => passwordInput.forceActiveFocus())
            }
        }
    }

    Connections {
        target: LockState
        function onFailedChanged() {
            if (LockState.failed)
                passwordInput.clear()
        }
    }
}
