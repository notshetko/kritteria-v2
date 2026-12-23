pragma ComponentBehavior: Bound

import QtQuick
import qs.config
import qs.services

// Panel inline de Bluetooth dentro de la Dynamic Island.
Rectangle {
    id: root

    readonly property var items: BluetoothService.enabled ? BluetoothService.devices.slice(0, 6) : []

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
                text: "bluetooth"
                font.family: Config.options.appearance.iconFontFamily
                font.pixelSize: 15
                color: Theme.mint
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 110
                text: "Dispositivos Bluetooth"
                color: Theme.glassText
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 11
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }
            Rectangle {
                visible: BluetoothService.enabled
                width: scanText.implicitWidth + 14
                height: 22
                radius: 8
                color: scanArea.containsMouse || BluetoothService.discovering ? Theme.mintSoft : Theme.glassSoft
                Text {
                    id: scanText
                    anchors.centerIn: parent
                    text: BluetoothService.discovering ? "Buscando…" : "Escanear"
                    color: Theme.mint
                    font.family: Config.options.appearance.fontFamily
                    font.pixelSize: 9
                    font.weight: Font.DemiBold
                }
                MouseArea {
                    id: scanArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        BluetoothService.toggleScan()
                        ToastService.show(BluetoothService.discovering ? "Buscando dispositivos" : "Búsqueda detenida", "bluetooth_searching")
                    }
                }
            }
        }

        Text {
            visible: !BluetoothService.enabled
            width: parent.width
            text: "Bluetooth está desactivado"
            color: Theme.glassTextMuted
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 10
        }
        Text {
            visible: BluetoothService.enabled && root.items.length === 0
            width: parent.width
            text: "Sin dispositivos visibles"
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
                readonly property bool paired: row.modelData?.paired ?? false

                width: content.width
                height: 34
                radius: 10
                color: devArea.containsMouse ? Theme.glassCardHover : "transparent"

                Behavior on color { ColorAnimation { duration: 110 } }

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    spacing: 8

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.modelData?.icon ?? "devices"
                        font.family: Config.options.appearance.iconFontFamily
                        font.pixelSize: 16
                        color: row.connected ? Theme.mint : Theme.glassTextSecondary
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 26 - stateText.width - 16
                        text: row.modelData?.name || row.modelData?.address || "Dispositivo"
                        color: row.connected ? Theme.mint : Theme.glassText
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 11
                        font.weight: row.connected ? Font.DemiBold : Font.Normal
                        elide: Text.ElideRight
                    }
                    Text {
                        id: stateText
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.connected ? "Desconectar" : (row.paired ? "Conectar" : "Emparejar")
                        color: row.connected ? Theme.glassTextSecondary : Theme.mint
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 9
                        font.weight: Font.DemiBold
                    }
                }

                MouseArea {
                    id: devArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        const name = row.modelData?.name || "Dispositivo"
                        BluetoothService.toggleDevice(row.modelData)
                        ToastService.show(row.connected ? "Desconectando " + name : "Conectando " + name, "bluetooth")
                    }
                }
            }
        }
    }
}
