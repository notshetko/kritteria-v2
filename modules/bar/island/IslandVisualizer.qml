pragma ComponentBehavior: Bound

import QtQuick
import qs.config
import qs.services

Item {
    id: root

    property int bars: 14
    property real barWidth: 3
    property real barSpacing: 2
    property real maxBarHeight: 22
    property real minBarHeight: 2
    property real barOpacity: 0.65
    property color color: Theme.accent

    readonly property var values: CavaService.values
    readonly property real contentWidth: Math.max(0, bars * barWidth + Math.max(0, bars - 1) * barSpacing)

    implicitWidth: contentWidth
    implicitHeight: maxBarHeight
    width: implicitWidth
    height: implicitHeight

    function sample(index) {
        const vals = root.values || []
        if (vals.length === 0)
            return 0
        const idx = Math.min(vals.length - 1, Math.floor(index / Math.max(1, root.bars) * vals.length))
        return Math.max(0, Math.min(1000, vals[idx] || 0)) / 1000
    }

    Row {
        anchors.centerIn: parent
        spacing: root.barSpacing

        Repeater {
            model: root.bars

            Rectangle {
                required property int index
                width: root.barWidth
                height: Math.max(root.minBarHeight, root.sample(index) * root.maxBarHeight)
                radius: width / 2
                color: root.color
                opacity: root.barOpacity
                anchors.verticalCenter: parent.verticalCenter

                Behavior on height { NumberAnimation { duration: 90; easing.type: Easing.OutCubic } }
            }
        }
    }
}
