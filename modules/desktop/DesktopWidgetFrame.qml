pragma ComponentBehavior: Bound

import QtQuick
import qs.config
import qs.services
import qs.modules.lyrics

Item {
    id: frame

    required property var widgetData

    readonly property bool editing: !DesktopWidgets.locked

    x: widgetData.x
    y: widgetData.y
    width: widgetData.w
    height: widgetData.h

    function restoreBindings() {
        frame.x = Qt.binding(() => frame.widgetData.x)
        frame.y = Qt.binding(() => frame.widgetData.y)
    }

    Rectangle {
        anchors.fill: parent
        radius: 16
        color: Theme.islandBackground
        border.width: frame.editing ? 1 : 0
        border.color: Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.6)
    }

    Loader {
        id: content
        anchors.fill: parent
        anchors.margins: 10
        sourceComponent: {
            switch (frame.widgetData.type) {
                case "cavaVisualizer": return cavaComp
                case "lyrics": return lyricsComp
                default: return null
            }
        }
        onLoaded: {
            if (item) {
                item.config = frame.widgetData
                item.editing = Qt.binding(() => frame.editing)
            }
        }
    }

    Rectangle {
        visible: frame.editing
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.margins: 6
        width: 20
        height: 20
        radius: 7
        color: Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.85)
        Text {
            anchors.centerIn: parent
            text: "drag_indicator"
            font.family: Config.options.appearance.iconFontFamily
            font.pixelSize: 13
            color: Theme.accentText
        }
    }

    MouseArea {
        id: dragArea
        anchors.fill: parent
        enabled: frame.editing
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        hoverEnabled: true
        cursorShape: Qt.SizeAllCursor
        drag.target: frame
        drag.axis: Drag.XAndYAxis
        drag.minimumX: 0
        drag.minimumY: 0
        drag.maximumX: frame.parent ? frame.parent.width - frame.width : 99999
        drag.maximumY: frame.parent ? frame.parent.height - frame.height : 99999

        onClicked: mouse => {
            if (mouse.button === Qt.RightButton && content.item && content.item.cycleMode)
                content.item.cycleMode()
        }
        onReleased: mouse => {
            if (!frame.editing)
                return
            frame.widgetData.x = frame.x
            frame.widgetData.y = frame.y
            DesktopWidgets.commit()
            frame.restoreBindings()
        }
    }

    Component {
        id: cavaComp
        CavaVisualizerWidget {}
    }

    Component {
        id: lyricsComp
        LyricsWidget {}
    }
}
