pragma ComponentBehavior: Bound

import QtQuick
import qs.config
import qs.services

Item {
    id: root

    property var config: ({ mode: "bars" })
    property bool editing: false

    readonly property var modes: ["bars", "mirror", "ring", "dots"]
    readonly property string mode: (root.config && root.config.mode) ? root.config.mode : "bars"
    readonly property var values: CavaService.values
    readonly property int bands: 32

    function cycleMode() {
        if (!root.config)
            return
        const i = root.modes.indexOf(root.mode)
        root.config.mode = root.modes[(i + 1) % root.modes.length]
        DesktopWidgets.save()
        canvas.requestPaint()
    }

    function rgba(c, a) {
        const alpha = (a === undefined) ? 1 : a
        return "rgba(" + Math.round(c.r * 255) + "," + Math.round(c.g * 255) + ","
            + Math.round(c.b * 255) + "," + alpha + ")"
    }

    function sample(i, n) {
        const vals = root.values || []
        if (vals.length === 0)
            return 0
        const idx = Math.min(vals.length - 1, Math.floor(i / n * vals.length))
        return Math.max(0, Math.min(1000, vals[idx] || 0)) / 1000
    }

    function paint(ctx, w, h) {
        ctx.clearRect(0, 0, w, h)
        const n = root.bands
        const accent = root.rgba(Theme.accent)

        if (root.mode === "bars" || root.mode === "mirror") {
            const gap = 3
            const bw = Math.max(2, (w - gap * (n - 1)) / n)
            ctx.lineCap = "round"
            ctx.strokeStyle = accent
            ctx.lineWidth = Math.max(2, bw * 0.68)
            for (let i = 0; i < n; i++) {
                const v = root.sample(i, n)
                const bh = Math.max(2, v * (root.mode === "mirror" ? h / 2 : h))
                const x = i * (bw + gap) + bw / 2
                ctx.beginPath()
                if (root.mode === "bars") {
                    ctx.moveTo(x, h - 1)
                    ctx.lineTo(x, Math.max(1, h - bh))
                } else {
                    ctx.moveTo(x, h / 2 - bh)
                    ctx.lineTo(x, h / 2 + bh)
                }
                ctx.stroke()
            }
        } else if (root.mode === "ring") {
            const cx = w / 2
            const cy = h / 2
            const r = Math.min(w, h) * 0.30
            ctx.lineCap = "round"
            for (let i = 0; i < n; i++) {
                const v = root.sample(i, n)
                const ang = (i / n) * Math.PI * 2 - Math.PI / 2
                const inner = r
                const outer = r + 4 + v * Math.min(w, h) * 0.22
                ctx.beginPath()
                ctx.strokeStyle = accent
                ctx.lineWidth = Math.max(2, (Math.PI * 2 * r / n) * 0.55)
                ctx.moveTo(cx + Math.cos(ang) * inner, cy + Math.sin(ang) * inner)
                ctx.lineTo(cx + Math.cos(ang) * outer, cy + Math.sin(ang) * outer)
                ctx.stroke()
            }
        } else if (root.mode === "dots") {
            const gap = 4
            const step = (w - gap * (n - 1)) / n
            for (let i = 0; i < n; i++) {
                const v = root.sample(i, n)
                const rad = 1.5 + v * Math.min(step, h * 0.42)
                const x = i * (step + gap) + step / 2
                const y = h / 2
                ctx.beginPath()
                ctx.fillStyle = accent
                ctx.arc(x, y, rad, 0, Math.PI * 2)
                ctx.fill()
            }
        }
    }

    Canvas {
        id: canvas
        anchors.fill: parent

        onPaint: {
            const ctx = getContext("2d")
            root.paint(ctx, width, height)
        }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.RightButton
        onClicked: root.cycleMode()
    }

    Text {
        visible: root.editing
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        text: root.mode
        color: Theme.textMuted
        font.family: Config.options.appearance.fontFamily
        font.pixelSize: 9
    }

    Connections {
        target: CavaService
        function onValuesChanged() { canvas.requestPaint() }
    }
    onModeChanged: canvas.requestPaint()
    onValuesChanged: canvas.requestPaint()
    onWidthChanged: canvas.requestPaint()
    onHeightChanged: canvas.requestPaint()
    Component.onCompleted: canvas.requestPaint()
}
