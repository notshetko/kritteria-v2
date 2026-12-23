pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import qs.config
import qs.services

// Panel inline de redes Wi-Fi dentro de la Dynamic Island.
Rectangle {
    id: root

    property var pendingNetwork: null
    property string psk: ""

    readonly property var items: NetworkService.wifiEnabled ? NetworkService.sortedNetworks.slice(0, 6) : []

    implicitHeight: content.implicitHeight + 20
    radius: 14
    color: Theme.glassCard
    border.width: 1
    border.color: Theme.glassBorder

    Column {
        id: content
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 10
        spacing: 7

        Row {
            width: parent.width
            spacing: 6
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "wifi"
                font.family: Config.options.appearance.iconFontFamily
                font.pixelSize: 15
                color: Theme.mint
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 24
                text: "Redes Wi-Fi"
                color: Theme.glassText
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }
        }

        Text {
            visible: !NetworkService.wifiEnabled
            width: parent.width
            text: "Wi-Fi está desactivado"
            color: Theme.glassTextMuted
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 10
        }
        Text {
            visible: NetworkService.wifiEnabled && root.items.length === 0
            width: parent.width
            text: "Buscando redes…"
            color: Theme.glassTextMuted
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 10
        }

        Repeater {
            model: root.items
            delegate: Rectangle {
                id: row
                required property var modelData
                readonly property bool connected: row.modelData?.connected ?? false
                readonly property bool secure: NetworkService.isSecure(row.modelData)
                readonly property bool pending: root.pendingNetwork === row.modelData

                width: content.width
                height: 34
                radius: 10
                color: row.pending || netArea.containsMouse ? Theme.glassCardHover : "transparent"

                Behavior on color { ColorAnimation { duration: 110 } }

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    spacing: 8

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.connected ? "wifi" : (row.secure ? "lock" : "wifi")
                        font.family: Config.options.appearance.iconFontFamily
                        font.pixelSize: 15
                        color: row.connected ? Theme.mint : Theme.glassTextSecondary
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 24 - signalIcon.width - 16
                        text: row.modelData?.name ?? "Red"
                        color: row.connected ? Theme.mint : Theme.glassText
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 11
                        font.weight: row.connected ? Font.DemiBold : Font.Normal
                        elide: Text.ElideRight
                    }
                    Text {
                        id: signalIcon
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.connected ? "check_circle" : "chevron_right"
                        font.family: Config.options.appearance.iconFontFamily
                        font.pixelSize: 15
                        color: row.connected ? Theme.mint : Theme.glassTextMuted
                    }
                }

                MouseArea {
                    id: netArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (row.pending) {
                            root.pendingNetwork = null
                            root.psk = ""
                        } else if (row.secure && !row.connected) {
                            root.pendingNetwork = row.modelData
                            root.psk = ""
                        } else {
                            root.pendingNetwork = null
                            NetworkService.connect(row.modelData, "")
                            ToastService.show(row.connected ? "Reconectando a " + row.modelData.name : "Conectando a " + row.modelData.name, "wifi")
                        }
                    }
                }

                Rectangle {
                    visible: row.pending
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.leftMargin: 26
                    anchors.rightMargin: 4
                    height: 38
                    z: 4
                    radius: 10
                    color: Theme.glass
                    border.width: 1
                    border.color: Theme.glassBorderStrong

                    TextInput {
                        id: pskInput
                        anchors.left: parent.left
                        anchors.leftMargin: 10
                        anchors.right: connectBtn.left
                        anchors.rightMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        echoMode: TextInput.Password
                        color: Theme.glassText
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 11
                        selectionColor: Theme.mint
                        selectedTextColor: Theme.mintText
                        onTextChanged: root.psk = text
                        onAccepted: {
                            if (root.pendingNetwork) {
                                NetworkService.connect(root.pendingNetwork, root.psk)
                                ToastService.show("Conectando a " + root.pendingNetwork.name, "wifi")
                                root.pendingNetwork = null
                                root.psk = ""
                            }
                        }
                        Component.onCompleted: if (visible) forceActiveFocus()
                        Text {
                            anchors.fill: parent
                            verticalAlignment: Text.AlignVCenter
                            visible: pskInput.text.length === 0
                            text: "Contraseña"
                            color: Theme.glassTextMuted
                            font.family: Config.options.appearance.fontFamily
                            font.pixelSize: 11
                        }
                    }

                    Rectangle {
                        id: connectBtn
                        anchors.right: parent.right
                        anchors.rightMargin: 4
                        anchors.verticalCenter: parent.verticalCenter
                        width: 66
                        height: 28
                        radius: 10
                        color: connectArea.containsMouse ? Qt.lighter(Theme.mint, 1.08) : Theme.mint
                        Text {
                            anchors.centerIn: parent
                            text: "Conectar"
                            color: Theme.mintText
                            font.family: Config.options.appearance.fontFamily
                            font.pixelSize: 9
                            font.weight: Font.Bold
                        }
                        MouseArea {
                            id: connectArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (!root.pendingNetwork)
                                    return
                                NetworkService.connect(root.pendingNetwork, root.psk)
                                ToastService.show("Conectando a " + root.pendingNetwork.name, "wifi")
                                root.pendingNetwork = null
                                root.psk = ""
                            }
                        }
                    }
                }
            }
        }
    }
}
