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
                color: Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.05)
            }
            GradientStop {
                position: 0.45
                color: "transparent"
            }
            GradientStop {
                position: 1.0
                color: Qt.rgba(Theme.surfaceContainerLowest.r, Theme.surfaceContainerLowest.g,
                    Theme.surfaceContainerLowest.b, 0.35)
            }
        }
    }

    Column {
        anchors.centerIn: parent
        spacing: 14

        Text {
            id: timeText
            anchors.horizontalCenter: parent.horizontalCenter
            color: Theme.textPrimary
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 76
            font.weight: Font.Light
            font.letterSpacing: -1.5
        }

        Text {
            id: dateText
            anchors.horizontalCenter: parent.horizontalCenter
            color: Theme.textSecondary
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 14
            font.letterSpacing: 0.2
        }

        Item {
            width: 1
            height: 16
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 10

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 32
                height: 32
                radius: 16
                color: Theme.accentSoft

                Text {
                    anchors.centerIn: parent
                    text: "person"
                    font.family: Config.options.appearance.iconFontFamily
                    font.pixelSize: 18
                    color: Theme.accent
                }
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: LockState.userName
                color: Theme.textPrimary
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 15
                font.weight: Font.DemiBold
            }
        }

        Item {
            width: 1
            height: 10
        }

        Rectangle {
            id: card
            anchors.horizontalCenter: parent.horizontalCenter
            width: 380
            height: 54
            radius: 27
            color: Theme.controlBackground
            border.width: 1
            border.color: LockState.failed
                ? Theme.danger
                : (passwordInput.activeFocus ? Theme.accent : Theme.cardBorder)

            Behavior on border.color {
                ColorAnimation { duration: 140 }
            }

            TextInput {
                id: passwordInput
                anchors.fill: parent
                anchors.leftMargin: 20
                anchors.rightMargin: 58
                verticalAlignment: TextInput.AlignVCenter
                echoMode: TextInput.Password
                passwordCharacter: "•"
                color: Theme.textPrimary
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 14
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
                anchors.leftMargin: 20
                visible: passwordInput.text.length === 0
                text: "Contraseña"
                color: Theme.textMuted
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 14
            }

            Rectangle {
                anchors.right: parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                width: 38
                height: 38
                radius: 19
                color: unlockArea.containsMouse ? Qt.lighter(Theme.accent, 1.08) : Theme.accent

                Behavior on color { ColorAnimation { duration: 120 } }

                Text {
                    anchors.centerIn: parent
                    text: "arrow_forward"
                    font.family: Config.options.appearance.iconFontFamily
                    font.pixelSize: 19
                    color: Theme.accentText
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
            width: 380
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            text: LockState.unlocking
                ? "Verificando…"
                : (LockState.failed
                    ? "Contraseña incorrecta. Inténtalo de nuevo."
                    : "Escribe tu contraseña y presiona Enter")
            color: LockState.failed ? Theme.danger : Theme.textMuted
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 11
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
