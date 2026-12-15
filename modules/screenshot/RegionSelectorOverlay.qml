pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services

PanelWindow {
    id: overlay

    screen: ScreenshotService.targetScreen
    visible: ScreenshotService.selecting
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore

    WlrLayershell.namespace: "kritteria:region"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: overlay.visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    property int startX: -1
    property int startY: -1
    property int curX: 0
    property int curY: 0

    readonly property int selX: Math.min(startX, curX)
    readonly property int selY: Math.min(startY, curY)
    readonly property int selW: Math.abs(curX - startX)
    readonly property int selH: Math.abs(curY - startY)
    readonly property bool dragging: startX >= 0

    function reset() {
        startX = -1
        startY = -1
        curX = 0
        curY = 0
    }

    onVisibleChanged: {
        if (visible) {
            reset()
            keyCatcher.forceActiveFocus()
        }
    }

    Item {
        id: keyCatcher
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: ScreenshotService.cancel()
    }

    Image {
        anchors.fill: parent
        source: ScreenshotService.freezePath !== "" ? "file://" + ScreenshotService.freezePath : ""
        fillMode: Image.PreserveAspectFit
        cache: false
    }

    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: 0.5
        visible: !overlay.dragging
    }

    Rectangle {
        visible: overlay.dragging
        x: 0
        y: 0
        width: parent.width
        height: overlay.selY
        color: "#000000"
        opacity: 0.5
    }
    Rectangle {
        visible: overlay.dragging
        x: 0
        y: overlay.selY + overlay.selH
        width: parent.width
        height: parent.height - overlay.selY - overlay.selH
        color: "#000000"
        opacity: 0.5
    }
    Rectangle {
        visible: overlay.dragging
        x: 0
        y: overlay.selY
        width: overlay.selX
        height: overlay.selH
        color: "#000000"
        opacity: 0.5
    }
    Rectangle {
        visible: overlay.dragging
        x: overlay.selX + overlay.selW
        y: overlay.selY
        width: parent.width - overlay.selX - overlay.selW
        height: overlay.selH
        color: "#000000"
        opacity: 0.5
    }

    Rectangle {
        visible: overlay.dragging
        x: overlay.selX
        y: overlay.selY
        width: overlay.selW
        height: overlay.selH
        color: Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.06)
        border.width: 1.5
        border.color: Theme.accent
    }

    Rectangle {
        visible: overlay.dragging
        x: Math.max(8, Math.min(overlay.selX, overlay.width - width - 8))
        y: overlay.selY > 36 ? overlay.selY - 32 : overlay.selY + overlay.selH + 8
        width: sizeText.implicitWidth + 20
        height: 26
        radius: 10
        color: Theme.controlBackground
        border.width: 1
        border.color: Theme.islandBorder

        Text {
            id: sizeText
            anchors.centerIn: parent
            text: overlay.selW + " × " + overlay.selH
            color: Theme.textPrimary
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 11
        }
    }

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 28
        width: hintRow.implicitWidth + 26
        height: 36
        radius: 18
        color: Theme.islandExpandedBackground
        border.width: 1
        border.color: Theme.islandBorder

        Row {
            id: hintRow
            anchors.centerIn: parent
            spacing: 8

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "crop_free"
                font.family: Config.options.appearance.iconFontFamily
                font.pixelSize: 16
                color: Theme.accent
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Arrastra para capturar · clic derecho o Esc cancela"
                color: Theme.textPrimary
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 11
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.CrossCursor
        hoverEnabled: true

        onPressed: mouse => {
            if (mouse.button === Qt.RightButton) {
                ScreenshotService.cancel()
                return
            }
            overlay.startX = mouse.x
            overlay.startY = mouse.y
            overlay.curX = mouse.x
            overlay.curY = mouse.y
        }

        onPositionChanged: mouse => {
            if (!overlay.dragging)
                return
            overlay.curX = mouse.x
            overlay.curY = mouse.y
        }

        onReleased: mouse => {
            if (mouse.button === Qt.RightButton || !overlay.dragging)
                return
            if (overlay.selW >= 4 && overlay.selH >= 4) {
                const originX = overlay.screen ? overlay.screen.x : 0
                const originY = overlay.screen ? overlay.screen.y : 0
                ScreenshotService.capture(originX + overlay.selX, originY + overlay.selY, overlay.selW, overlay.selH)
            } else {
                ScreenshotService.cancel()
            }
            overlay.reset()
        }
    }
}
