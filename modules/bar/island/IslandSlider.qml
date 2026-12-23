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

    implicitHeight: 34

    Text {
        id: iconText
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        width: 26
        horizontalAlignment: Text.AlignHCenter
        text: root.icon
        font.family: Config.options.appearance.iconFontFamily
        font.pixelSize: 19
        color: Theme.mint

        MouseArea {
            anchors.fill: parent
            anchors.margins: -4
            cursorShape: Qt.PointingHandCursor
            onClicked: root.moved(root.value > 0 ? 0 : root.to)
        }
    }

    Rectangle {
        id: valuePill
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: 48
        height: 24
        radius: 12
        color: Theme.glassCard
        border.width: 1
        border.color: Theme.glassBorder

        Text {
            anchors.centerIn: parent
            text: root.valueText
            color: Theme.glassText
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 10
            font.weight: Font.DemiBold
        }
    }

    Slider {
        id: slider
        anchors.left: iconText.right
        anchors.leftMargin: 10
        anchors.right: valuePill.left
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        height: 34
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
            color: Qt.rgba(1, 1, 1, 0.12)

            Rectangle {
                width: slider.visualPosition * parent.width
                height: parent.height
                radius: 4
                color: Theme.mint
            }
        }

        handle: Rectangle {
            x: slider.leftPadding + slider.visualPosition * (slider.availableWidth - width)
            y: slider.topPadding + slider.availableHeight / 2 - height / 2
            width: 17
            height: 17
            radius: 9
            color: Theme.mint
            border.width: 2
            border.color: Qt.rgba(0.03, 0.12, 0.14, 0.55)
        }
    }
}
