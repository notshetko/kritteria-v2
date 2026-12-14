pragma ComponentBehavior: Bound

import QtQuick
import qs.config
import qs.services

FocusScope {
    id: root

    function updateClock() {
        const now = new Date()
        timeText.text = Qt.formatTime(now, "hh:mm")
        dateText.text = Qt.formatDate(now, "dddd, d MMMM")
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.background
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop {
                position: 0.0
                color: Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.10)
            }
            GradientStop {
                position: 0.55
                color: "transparent"
            }
            GradientStop {
                position: 1.0
                color: Qt.rgba(Theme.surfaceContainerLowest.r, Theme.surfaceContainerLowest.g,
                    Theme.surfaceContainerLowest.b, 0.85)
            }
        }
    }

    Rectangle {
        width: 620
        height: 620
        radius: 310
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: -180
        color: Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.07)
    }

    Column {
        anchors.centerIn: parent
        spacing: 14

        Text {
            id: timeText
            anchors.horizontalCenter: parent.horizontalCenter
            color: Theme.textPrimary
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 84
            font.weight: Font.Light
        }

        Text {
            id: dateText
            anchors.horizontalCenter: parent.horizontalCenter
            color: Theme.textSecondary
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 17
        }

        Item {
            width: 1
            height: 18
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 9

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "person"
                font.family: Config.options.appearance.iconFontFamily
                font.pixelSize: 22
                color: Theme.accent
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: LockState.userName
                color: Theme.textPrimary
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 16
                font.weight: Font.DemiBold
            }
        }

        Item {
            width: 1
            height: 6
        }

        Rectangle {
            id: card
            anchors.horizontalCenter: parent.horizontalCenter
            width: 360
            height: 56
            radius: 18
            color: Theme.islandBackground
            border.width: passwordInput.activeFocus ? 2 : 1
            border.color: LockState.failed
                ? Theme.danger
                : (passwordInput.activeFocus ? Theme.accent : Theme.islandBorder)
            Behavior on border.color {
                ColorAnimation { duration: 120 }
            }

            TextInput {
                id: passwordInput
                anchors.fill: parent
                anchors.leftMargin: 18
                anchors.rightMargin: 58
                verticalAlignment: TextInput.AlignVCenter
                echoMode: TextInput.Password
                passwordCharacter: "•"
                color: Theme.textPrimary
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 15
                selectionColor: Theme.accent
                selectedTextColor: Theme.accentText
                focus: true

                onTextChanged: {
                    if (text.length > 0)
                        LockState.failed = false
                    LockState.password = text
                }
                onAccepted: LockState.tryUnlock()
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: 18
                visible: passwordInput.text.length === 0
                text: "Contraseña"
                color: Theme.textMuted
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 15
            }

            Rectangle {
                anchors.right: parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                width: 40
                height: 40
                radius: 13
                color: unlockArea.containsMouse ? Theme.accent : Theme.surfaceContainerHigh
                Behavior on color {
                    ColorAnimation { duration: 120 }
                }

                Text {
                    anchors.centerIn: parent
                    text: "arrow_forward"
                    font.family: Config.options.appearance.iconFontFamily
                    font.pixelSize: 20
                    color: unlockArea.containsMouse ? Theme.accentText : Theme.textPrimary
                }

                MouseArea {
                    id: unlockArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: LockState.tryUnlock()
                }
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 360
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            text: LockState.unlocking
                ? "Verificando…"
                : (LockState.failed
                    ? "Contraseña incorrecta. Inténtalo de nuevo."
                    : "Escribe tu contraseña y presiona Enter")
            color: LockState.failed ? Theme.danger : Theme.textMuted
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 12
        }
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
