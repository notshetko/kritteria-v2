pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import qs.config

Item {
    id: root

    property string icon: ""
    property real from: 0
    property real to: 1
    property real value: 0
    property string valueText: Math.round(root.value * 100) + "%"

    signal moved(real value)

    implicitHeight: 32

    Row {
        anchors.fill: parent
        spacing: 10

        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: 24
            horizontalAlignment: Text.AlignHCenter
            text: root.icon
            font.family: Config.options.appearance.iconFontFamily
            font.pixelSize: 18
            color: Theme.textSecondary
            MouseArea {
                anchors.fill: parent
                anchors.margins: -4
                cursorShape: Qt.PointingHandCursor
                onClicked: root.moved(root.value > 0 ? 0 : root.to)
            }
        }

        Slider {
            id: slider
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 24 - 10 - 46
            from: root.from
            to: root.to

            Binding on value {
                value: root.value
                when: !slider.pressed
                restoreMode: Binding.RestoreBindingOrValue
            }

            onMoved: root.moved(slider.value)

            background: Rectangle {
                x: slider.leftPadding
                y: slider.topPadding + slider.availableHeight / 2 - height / 2
                width: slider.availableWidth
                height: 8
                radius: 4
                color: Theme.controlBackground

                Rectangle {
                    width: slider.visualPosition * parent.width
                    height: parent.height
                    radius: 4
                    color: Theme.accent
                }
            }

            handle: Rectangle {
                x: slider.leftPadding + slider.visualPosition * (slider.availableWidth - width)
                y: slider.topPadding + slider.availableHeight / 2 - height / 2
                width: 16
                height: 16
                radius: 8
                color: Theme.accent
            }
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 46
            height: 22
            radius: 11
            color: Theme.controlBackground

            Text {
                anchors.centerIn: parent
                text: root.valueText
                color: Theme.textSecondary
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 10
            }
        }
    }
}
