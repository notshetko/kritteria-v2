pragma ComponentBehavior: Bound

import QtQuick
import qs.config
import qs.services

// Widget de escritorio: medidores circulares de CPU, RAM y disco.
Item {
    id: root

    property var config: ({})
    property bool editing: false

    readonly property var gauges: [
        { label: "CPU", glyph: "memory", value: SystemMonitorService.cpu, tint: SystemMonitorService.cpu >= 85 ? Theme.dangerGlass : Theme.mint },
        { label: "RAM", glyph: "developer_board", value: SystemMonitorService.ram, tint: SystemMonitorService.ram >= 85 ? Theme.dangerGlass : "#8fb8ff" },
        { label: "Disco", glyph: "hard_drive", value: SystemMonitorService.disk, tint: SystemMonitorService.disk >= 85 ? Theme.dangerGlass : "#ffc66d" }
    ]

    Rectangle {
        anchors.fill: parent
        radius: 20
        color: Theme.glass
        border.width: 1
        border.color: Theme.glassBorderStrong
        clip: true

        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(Theme.mint.r, Theme.mint.g, Theme.mint.b, 0.055) }
                GradientStop { position: 1.0; color: "transparent" }
            }
        }

        Column {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 6

            Row {
                width: parent.width
                spacing: 7

                Rectangle {
                    width: 26
                    height: 26
                    radius: 9
                    color: Theme.mintSoft
                    Text {
                        anchors.centerIn: parent
                        text: "monitor_heart"
                        font.family: Config.options.appearance.iconFontFamily
                        font.pixelSize: 15
                        color: Theme.mint
                    }
                }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 0
                    Text {
                        text: "Estado del sistema"
                        color: Theme.glassText
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                    }
                    Text {
                        text: "Recursos en tiempo real"
                        color: Theme.glassTextMuted
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 8
                    }
                }
            }

            Row {
                id: gaugesRow
                width: parent.width
                spacing: 8

                Repeater {
                    model: root.gauges

                    delegate: Item {
                        id: gaugeItem
                        required property var modelData
                        readonly property int value: Math.max(0, Math.min(100, Number(gaugeItem.modelData.value) || 0))
                        readonly property color tint: gaugeItem.modelData.tint

                        width: (gaugesRow.width - 16) / 3
                        height: 82

                        Item {
                            id: dial
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 62
                            height: 62

                            Canvas {
                                id: dialCanvas
                                anchors.fill: parent

                                onPaint: {
                                    const ctx = getContext("2d")
                                    ctx.reset()
                                    const cx = width / 2
                                    const cy = height / 2
                                    const lw = 6
                                    const r = Math.min(width, height) / 2 - lw / 2 - 1
                                    ctx.lineCap = "round"
                                    ctx.lineWidth = lw

                                    // pista
                                    ctx.beginPath()
                                    ctx.strokeStyle = "rgba(255,255,255,0.10)"
                                    ctx.arc(cx, cy, r, 0, Math.PI * 2)
                                    ctx.stroke()

                                    // valor
                                    const frac = Math.max(0.004, gaugeItem.value / 100)
                                    const start = -Math.PI / 2
                                    ctx.beginPath()
                                    ctx.strokeStyle = gaugeItem.tint
                                    ctx.arc(cx, cy, r, start, start + Math.PI * 2 * frac)
                                    ctx.stroke()

                                    // marcas interiores
                                    ctx.beginPath()
                                    ctx.strokeStyle = "rgba(255,255,255,0.14)"
                                    ctx.lineWidth = 2
                                    ctx.arc(cx, cy, r - 7, 0, Math.PI * 2)
                                    ctx.stroke()
                                }

                                onWidthChanged: requestPaint()
                                onHeightChanged: requestPaint()
                            }

                            Text {
                                anchors.centerIn: parent
                                text: gaugeItem.value + "%"
                                color: gaugeItem.tint
                                font.family: Config.options.appearance.fontFamily
                                font.pixelSize: 14
                                font.weight: Font.Bold
                            }

                            Connections {
                                target: gaugeItem
                                function onValueChanged() { dialCanvas.requestPaint() }
                                function onTintChanged() { dialCanvas.requestPaint() }
                            }
                        }

                        Row {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            spacing: 4
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: gaugeItem.modelData.glyph
                                font.family: Config.options.appearance.iconFontFamily
                                font.pixelSize: 12
                                color: Theme.glassTextSecondary
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: gaugeItem.modelData.label
                                color: Theme.glassTextSecondary
                                font.family: Config.options.appearance.fontFamily
                                font.pixelSize: 9
                                font.weight: Font.DemiBold
                            }
                        }
                    }
                }
            }
        }
    }
}
