pragma ComponentBehavior: Bound

import QtQuick
import qs.config
import qs.services
import qs.modules.lyrics

Item {
    id: frame

    required property var widgetData

    readonly property bool editing: !DesktopWidgets.locked
    readonly property bool isLyrics: frame.widgetData.type === "lyrics"
    readonly property bool lyricsStudioOpen: frame.isLyrics && content.item !== null && Boolean(content.item.settingsOpen)
    property real resizeStartWidth: -1
    property real resizeStartHeight: -1

    x: widgetData.x
    y: widgetData.y
    width: widgetData.w
    height: widgetData.h

    function restoreBindings() {
        frame.x = Qt.binding(() => frame.widgetData.x)
        frame.y = Qt.binding(() => frame.widgetData.y)
        frame.width = Qt.binding(() => frame.widgetData.w)
        frame.height = Qt.binding(() => frame.widgetData.h)
    }

    function clampWidth(value) {
        return frame.isLyrics
            ? Math.max(500, Math.min(2000, value))
            : Math.max(120, Math.min(2000, value))
    }

    function clampHeight(value) {
        return frame.isLyrics
            ? Math.max(280, Math.min(1000, value))
            : Math.max(80, Math.min(1600, value))
    }

    HoverHandler {
        id: frameHover
        enabled: frame.editing
    }

    Rectangle {
        anchors.fill: parent
        radius: Theme.radiusLg
        color: frame.editing
            ? Qt.rgba(Theme.mint.r, Theme.mint.g, Theme.mint.b, frame.isLyrics ? 0.03 : 0.055)
            : "transparent"
        border.width: frame.editing ? 1 : 0
        border.color: Qt.rgba(Theme.mint.r, Theme.mint.g, Theme.mint.b, 0.65)

        Behavior on color { ColorAnimation { duration: 140 } }
    }

    // Below the loaded widget so Lyrica's own controls and the resize handle can
    // receive pointer events; non-interactive lyric areas still drag the widget.
    MouseArea {
        id: dragArea
        anchors.fill: parent
        enabled: frame.editing && !frame.lyricsStudioOpen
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
            frame.widgetData.x = Math.round(frame.x)
            frame.widgetData.y = Math.round(frame.y)
            DesktopWidgets.setWidgetFields(frame.widgetData.id, { x: frame.widgetData.x, y: frame.widgetData.y })
            frame.restoreBindings()
        }
    }

    Loader {
        id: content
        anchors.fill: parent
        anchors.margins: frame.isLyrics ? 0 : 12
        sourceComponent: {
            switch (frame.widgetData.type) {
                case "cavaVisualizer": return cavaComp
                case "lyrics": return lyricsComp
                case "imageWidget": return imageComp
                case "systemGauge": return systemComp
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
        z: 60
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.margins: 8
        width: 22
        height: 22
        radius: 8
        color: Theme.mint
        Text {
            anchors.centerIn: parent
            text: "drag_indicator"
            font.family: Config.options.appearance.iconFontFamily
            font.pixelSize: 12
            color: Theme.mintText
        }
    }

    // Diagonal resize handle, ported from Lyrica's ResizeHandler.
    Canvas {
        id: resizeHandle
        z: 70
        width: 62
        height: 62
        anchors {
            right: parent.right
            bottom: parent.bottom
            rightMargin: -8
            bottomMargin: -8
        }
        opacity: (frameHover.hovered || resizeArea.containsMouse || resizeArea.pressed) ? 0.85 : 0
        visible: opacity > 0 && frame.editing

        Behavior on opacity { NumberAnimation { duration: 150 } }

        property color strokeCol: Theme.mintText
        onStrokeColChanged: requestPaint()
        Component.onCompleted: requestPaint()

        onPaint: {
            const ctx = getContext("2d")
            ctx.reset()
            ctx.strokeStyle = strokeCol
            ctx.lineWidth = 3
            ctx.lineCap = "round"
            ctx.beginPath()
            ctx.arc(width * 0.5, height * 0.5, width * 0.35, 0, Math.PI * 0.5)
            ctx.stroke()
        }

        MouseArea {
            id: resizeArea
            anchors.fill: parent
            anchors.margins: -6
            hoverEnabled: true
            cursorShape: Qt.SizeFDiagCursor
            preventStealing: true

            property real startX: 0
            property real startY: 0

            onPressed: mouse => {
                frame.resizeStartWidth = frame.width
                frame.resizeStartHeight = frame.height
                const globalPos = mapToItem(null, mouse.x, mouse.y)
                startX = globalPos.x
                startY = globalPos.y
            }
            onPositionChanged: mouse => {
                if (!pressed || frame.resizeStartWidth < 0)
                    return
                const globalPos = mapToItem(null, mouse.x, mouse.y)
                const dx = globalPos.x - startX
                const dy = globalPos.y - startY
                frame.width = frame.clampWidth(frame.resizeStartWidth + dx)
                frame.height = frame.clampHeight(frame.resizeStartHeight + dy)
            }
            onReleased: {
                if (frame.resizeStartWidth < 0)
                    return
                frame.widgetData.w = Math.round(frame.width)
                frame.widgetData.h = Math.round(frame.height)
                DesktopWidgets.setWidgetFields(frame.widgetData.id, { w: frame.widgetData.w, h: frame.widgetData.h })
                frame.resizeStartWidth = -1
                frame.resizeStartHeight = -1
                frame.restoreBindings()
            }
            onCanceled: {
                frame.resizeStartWidth = -1
                frame.resizeStartHeight = -1
                frame.restoreBindings()
            }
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

    Component {
        id: imageComp
        ImageWidget {}
    }

    Component {
        id: systemComp
        SystemGaugeWidget {}
    }
}
