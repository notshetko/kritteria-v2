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

    implicitHeight: 30

    Row {
        anchors.fill: parent
        spacing: 10

        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: 22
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
            width: parent.width - 22 - 10 - 42
            from: root.from
            to: root.to
            value: root.value

            onMoved: root.moved(slider.value)

            background: Rectangle {
                x: slider.leftPadding
                y: slider.topPadding + slider.availableHeight / 2 - height / 2
                width: slider.availableWidth
                height: 4
                radius: 2
                color: Theme.surfaceContainerHighest

                Rectangle {
                    width: slider.visualPosition * parent.width
                    height: parent.height
                    radius: 2
                    color: Theme.accent
                }
            }

            handle: Rectangle {
                x: slider.leftPadding + slider.visualPosition * (slider.availableWidth - width)
                y: slider.topPadding + slider.availableHeight / 2 - height / 2
                width: 14
                height: 14
                radius: 7
                color: Theme.accent
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: 42
            horizontalAlignment: Text.AlignRight
            text: root.valueText
            color: Theme.textSecondary
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 10
        }
    }
}
