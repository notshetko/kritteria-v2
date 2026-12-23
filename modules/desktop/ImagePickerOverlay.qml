pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import qs.config
import qs.services

// Gestor de imágenes: explora Imágenes / Pictures / Downloads, aplica una imagen
// o GIF al widget seleccionado y ajusta opacidad, radio (forma) y ajuste.
PanelWindow {
    id: win

    required property var monitor
    readonly property bool focusedMonitor: Hyprland.focusedMonitor?.name === monitor?.name
    readonly property var target: DesktopWidgets.widgets.find(w => w.id === UiState.imageTargetId) ?? null

    property var images: []
    property real opacityValue: 1
    property real radiusValue: 18
    property string fillValue: "cover"
    property string srcValue: ""
    property bool scanning: false

    function toUrl(path) {
        const parts = String(path ?? "").split("/")
        const encoded = parts.map((p, i) => i === 0 ? "" : encodeURIComponent(p))
        return "file://" + encoded.join("/")
    }

    function shortPath(path) {
        const text = String(path ?? "")
        const home = Quickshell.env("HOME") || ""
        if (home !== "" && text.startsWith(home))
            return "~" + text.slice(home.length)
        return text
    }

    function baseName(path) {
        const parts = String(path ?? "").split("/")
        return parts[parts.length - 1] || ""
    }

    function syncTarget() {
        if (!win.target) {
            win.srcValue = ""
            win.opacityValue = 1
            win.radiusValue = 18
            win.fillValue = "cover"
            return
        }
        win.srcValue = String(win.target.src ?? "")
        win.opacityValue = win.target.opacity !== undefined ? Number(win.target.opacity) : 1
        win.radiusValue = win.target.radius !== undefined ? Number(win.target.radius) : 18
        win.fillValue = win.target.fillMode ? String(win.target.fillMode) : "cover"
    }

    function scan() {
        if (scanProc.running)
            return
        win.scanning = true
        scanProc.running = true
    }

    function applyImage(path) {
        if (!UiState.imageTargetId) {
            ToastService.show("No hay widget de imagen seleccionado", "error")
            return
        }
        win.srcValue = String(path ?? "")
        DesktopWidgets.setWidgetFields(UiState.imageTargetId, { src: win.srcValue })
        ToastService.show("Imagen aplicada", "image")
    }

    function setOpacity(value) {
        win.opacityValue = Math.max(0.1, Math.min(1, value))
        if (UiState.imageTargetId)
            DesktopWidgets.setWidgetFields(UiState.imageTargetId, { opacity: win.opacityValue })
    }

    function setRadius(value) {
        win.radiusValue = Math.max(0, Math.min(999, value))
        if (UiState.imageTargetId)
            DesktopWidgets.setWidgetFields(UiState.imageTargetId, { radius: win.radiusValue })
    }

    function setFill(value) {
        win.fillValue = String(value)
        if (UiState.imageTargetId)
            DesktopWidgets.setWidgetFields(UiState.imageTargetId, { fillMode: win.fillValue })
    }

    function clearImage() {
        win.srcValue = ""
        if (UiState.imageTargetId)
            DesktopWidgets.setWidgetFields(UiState.imageTargetId, { src: "" })
        ToastService.show("Imagen quitada del widget", "hide_image")
    }

    screen: monitor
    visible: UiState.imagePickerOpen && focusedMonitor
    color: "transparent"

    WlrLayershell.namespace: "kritteria:image-picker"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    mask: Region {
        x: 0
        y: 0
        width: win.visible ? win.width : 0
        height: win.visible ? win.height : 0
    }

    onVisibleChanged: {
        if (visible) {
            win.syncTarget()
            win.scan()
            Qt.callLater(() => panel.forceActiveFocus())
        }
    }

    Connections {
        target: UiState
        function onImageTargetIdChanged() { win.syncTarget() }
        function onImagePickerOpenChanged() {
            if (UiState.imagePickerOpen) {
                win.syncTarget()
                win.scan()
                Qt.callLater(() => panel.forceActiveFocus())
            }
        }
    }

    Connections {
        target: DesktopWidgets
        function onWidgetsChanged() { win.syncTarget() }
        function onRevisionChanged() {
            if (UiState.imagePickerOpen)
                win.syncTarget()
        }
    }

    Process {
        id: scanProc
        command: ["bash", "-lc", "for d in \"$HOME/Imágenes\" \"$HOME/Pictures\" \"$HOME/Downloads\" \"$HOME/.config/kritteria-v2/wallpapers\"; do if [ -d \"$d\" ]; then find \"$d\" -maxdepth 4 -type f \\( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' -o -iname '*.gif' -o -iname '*.bmp' \\) -printf '%T@ %p\\n' 2>/dev/null; fi; done | sort -rn | cut -d' ' -f2- | head -n 180"]
        stdout: StdioCollector {
            onStreamFinished: {
                const text = String(this.text ?? "").trim()
                const list = text === "" ? [] : text.split("\n").map(s => s.trim()).filter(s => s.length > 0)
                win.images = list
                win.scanning = false
            }
        }
        onExited: win.scanning = false
    }

    component ToolBtn: Rectangle {
        id: tb
        required property string glyph
        required property string label
        property bool accent: false
        property bool active: false
        property bool danger: false
        signal activated()

        width: tbRow.implicitWidth + 24
        height: 34
        radius: 17
        color: tb.accent
            ? (tbArea.containsMouse ? Qt.lighter(Theme.mint, 1.06) : Theme.mint)
            : (tb.active ? Theme.mintSoft : (tbArea.containsMouse ? Theme.glassCardHover : Theme.glassCard))
        border.width: 1
        border.color: tb.accent ? "transparent" : (tb.active ? Theme.mint : Theme.glassBorder)

        Behavior on color { ColorAnimation { duration: 110 } }

        Row {
            id: tbRow
            anchors.centerIn: parent
            spacing: 5
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: tb.glyph
                font.family: Config.options.appearance.iconFontFamily
                font.pixelSize: 15
                color: tb.accent ? Theme.mintText : (tb.danger ? Theme.dangerGlass : (tb.active ? Theme.mint : Theme.glassTextSecondary))
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: tb.label
                color: tb.accent ? Theme.mintText : (tb.danger ? Theme.dangerGlass : (tb.active ? Theme.mint : Theme.glassText))
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 10
                font.weight: Font.DemiBold
            }
        }

        MouseArea {
            id: tbArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: tb.activated()
        }
    }

    component LabelSlider: Item {
        id: sl
        required property string label
        property real value: 0
        property real from: 0
        property real to: 1
        required property string suffix
        property int decimals: 0
        signal moved(real value)

        width: parent ? parent.width : 240
        implicitHeight: 46

        function fmt(v) {
            return (sl.decimals > 0 ? Number(v).toFixed(sl.decimals) : String(Math.round(v))) + sl.suffix
        }

        Row {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            spacing: 6

            Text {
                width: parent.width - valPill.width - 6
                text: sl.label
                color: Theme.glassTextSecondary
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 10
            }
            Rectangle {
                id: valPill
                width: 54
                height: 20
                radius: 8
                color: Theme.glassSoft
                Text {
                    anchors.centerIn: parent
                    text: sl.fmt(sl.value)
                    color: Theme.mint
                    font.family: Config.options.appearance.fontFamily
                    font.pixelSize: 9
                    font.weight: Font.DemiBold
                }
            }
        }

        Slider {
            id: slider
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 24
            from: sl.from
            to: sl.to

            Binding on value {
                value: sl.value
                when: !slider.pressed
                restoreMode: Binding.RestoreBindingOrValue
            }

            onMoved: sl.moved(slider.value)

            background: Rectangle {
                x: slider.leftPadding
                y: slider.topPadding + slider.availableHeight / 2 - height / 2
                width: slider.availableWidth
                height: 5
                radius: 3
                color: Qt.rgba(1, 1, 1, 0.12)
                Rectangle {
                    width: slider.visualPosition * parent.width
                    height: parent.height
                    radius: 3
                    color: Theme.mint
                }
            }

            handle: Rectangle {
                x: slider.leftPadding + slider.visualPosition * (slider.availableWidth - width)
                y: slider.topPadding + slider.availableHeight / 2 - height / 2
                width: 15
                height: 15
                radius: 8
                color: Theme.mint
                border.width: 2
                border.color: Qt.rgba(0.03, 0.12, 0.14, 0.55)
            }
        }
    }

    // fondo
    Rectangle {
        anchors.fill: parent
        color: Theme.scrimGlass
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: UiState.closeImagePicker()
    }

    Rectangle {
        id: panel
        anchors.centerIn: parent
        width: Math.min(1120, parent.width - 100)
        height: Math.min(720, parent.height - 100)
        radius: 26
        color: Theme.glass
        border.width: 1
        border.color: Theme.glassBorderStrong
        clip: true
        focus: win.visible

        Keys.onEscapePressed: UiState.closeImagePicker()

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onWheel: wheel => wheel.accepted = true
        }

        // cabecera
        Rectangle {
            id: headIcon
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.leftMargin: 22
            anchors.topMargin: 18
            width: 42
            height: 42
            radius: 14
            color: Theme.mint
            Text {
                anchors.centerIn: parent
                text: "photo_library"
                font.family: Config.options.appearance.iconFontFamily
                font.pixelSize: 22
                color: Theme.mintText
            }
        }

        Column {
            anchors.left: headIcon.right
            anchors.leftMargin: 12
            anchors.right: parent.right
            anchors.rightMargin: 170
            anchors.top: headIcon.top
            spacing: 2

            Text {
                text: "Gestor de imágenes"
                color: Theme.glassText
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 16
                font.weight: Font.Bold
            }
            Text {
                width: parent.width
                text: win.target
                    ? "Widget " + (win.target.id ?? "") + " · " + win.images.length + " imágenes encontradas"
                    : "Selecciona un widget de imagen en el escritorio"
                color: Theme.glassTextMuted
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 9
                elide: Text.ElideRight
            }
        }

        Row {
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.rightMargin: 20
            anchors.topMargin: 22
            spacing: 8

            ToolBtn {
                glyph: "refresh"
                label: win.scanning ? "Buscando…" : "Reescanear"
                onActivated: win.scan()
            }

            Rectangle {
                id: closeBtn
                width: 34
                height: 34
                radius: 12
                color: closeArea.containsMouse ? Theme.glassCardHover : Theme.glassSoft
                Text {
                    anchors.centerIn: parent
                    text: "close"
                    font.family: Config.options.appearance.iconFontFamily
                    font.pixelSize: 18
                    color: Theme.glassTextSecondary
                }
                MouseArea {
                    id: closeArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: UiState.closeImagePicker()
                }
            }
        }

        Rectangle {
            id: headerLine
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: headIcon.bottom
            anchors.topMargin: 12
            height: 1
            color: Theme.glassBorder
        }

        // cuerpo
        Item {
            id: body
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: headerLine.bottom
            anchors.bottom: parent.bottom
            anchors.margins: 18
            anchors.topMargin: 14

            // galería
            Rectangle {
                id: gallery
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: parent.width - side.width - 16
                radius: 18
                color: Theme.glassCard
                border.width: 1
                border.color: Theme.glassBorder
                clip: true

                GridView {
                    id: grid
                    anchors.fill: parent
                    anchors.margins: 12
                    clip: true
                    cellWidth: Math.max(130, Math.floor(width / 3))
                    cellHeight: 142
                    model: win.visible ? win.images : []
                    boundsBehavior: Flickable.StopAtBounds
                    cacheBuffer: 800

                    ScrollBar.vertical: ScrollBar {
                        policy: ScrollBar.AsNeeded
                        contentItem: Rectangle {
                            implicitWidth: 4
                            radius: 2
                            color: Theme.glassBorderStrong
                        }
                    }

                    delegate: Item {
                        id: imgCell
                        required property string modelData
                        readonly property string url: win.toUrl(imgCell.modelData)
                        readonly property bool selected: win.srcValue === imgCell.modelData

                        width: grid.cellWidth
                        height: grid.cellHeight

                        Rectangle {
                            id: imgCard
                            x: 5
                            y: 5
                            width: imgCell.width - 10
                            height: imgCell.height - 10
                            radius: 14
                            color: Theme.glassSoft
                            border.width: imgCell.selected || imgHover.hovered ? 2 : 1
                            border.color: imgCell.selected ? Theme.mint : (imgHover.hovered ? Theme.mint : Theme.glassBorder)
                            clip: true

                            Behavior on border.color { ColorAnimation { duration: 110 } }

                            Image {
                                id: thumb
                                anchors.fill: parent
                                source: imgCell.url
                                sourceSize.width: 360
                                sourceSize.height: 240
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                cache: true
                                smooth: true
                                visible: status !== Image.Error
                            }

                            Rectangle {
                                anchors.centerIn: parent
                                visible: thumb.status === Image.Error
                                width: 40
                                height: 40
                                radius: 13
                                color: Theme.mintSoft
                                Text {
                                    anchors.centerIn: parent
                                    text: "broken_image"
                                    font.family: Config.options.appearance.iconFontFamily
                                    font.pixelSize: 20
                                    color: Theme.mint
                                }
                            }

                            Rectangle {
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom
                                height: 44
                                gradient: Gradient {
                                    GradientStop { position: 0.0; color: "transparent" }
                                    GradientStop { position: 1.0; color: Qt.rgba(0.02, 0.03, 0.07, 0.88) }
                                }
                                Text {
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.bottom: parent.bottom
                                    anchors.leftMargin: 8
                                    anchors.rightMargin: 8
                                    anchors.bottomMargin: 6
                                    text: win.baseName(imgCell.modelData)
                                    color: Theme.glassText
                                    font.family: Config.options.appearance.fontFamily
                                    font.pixelSize: 9
                                    font.weight: Font.DemiBold
                                    elide: Text.ElideMiddle
                                }
                            }

                            Rectangle {
                                visible: imgCell.selected
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.rightMargin: 6
                                anchors.topMargin: 6
                                width: 24
                                height: 24
                                radius: 12
                                color: Theme.mint
                                Text {
                                    anchors.centerIn: parent
                                    text: "check"
                                    font.family: Config.options.appearance.iconFontFamily
                                    font.pixelSize: 15
                                    color: Theme.mintText
                                }
                            }

                            HoverHandler { id: imgHover }

                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: win.applyImage(imgCell.modelData)
                                onDoubleClicked: {
                                    win.applyImage(imgCell.modelData)
                                    UiState.closeImagePicker()
                                }
                            }
                        }
                    }
                }

                // vacío / cargando
                Column {
                    anchors.centerIn: parent
                    spacing: 8
                    visible: win.images.length === 0

                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 54
                        height: 54
                        radius: 18
                        color: Theme.glassSoft
                        Text {
                            anchors.centerIn: parent
                            text: win.scanning ? "hourglass_top" : "image_not_supported"
                            font.family: Config.options.appearance.iconFontFamily
                            font.pixelSize: 25
                            color: Theme.mint
                        }
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: win.scanning ? "Buscando imágenes…" : "No se encontraron imágenes"
                        color: Theme.glassTextSecondary
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 380
                        horizontalAlignment: Text.AlignHCenter
                        text: "Se buscan PNG, JPG, WEBP, GIF y BMP en ~/Imágenes, ~/Pictures, ~/Downloads y ~/.config/kritteria-v2/wallpapers."
                        color: Theme.glassTextMuted
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 9
                        wrapMode: Text.WordWrap
                    }
                }
            }

            // panel lateral de ajustes
            Rectangle {
                id: side
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: 280
                radius: 18
                color: Theme.glassCard
                border.width: 1
                border.color: Theme.glassBorder

                Column {
                    anchors.fill: parent
                    anchors.margins: 13
                    spacing: 8

                    Text {
                        text: "Vista previa y ajustes"
                        color: Theme.glassText
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                    }

                    Rectangle {
                        id: previewBox
                        readonly property bool previewGif: /\.gif$/i.test(win.srcValue)
                        readonly property int previewFill: win.fillValue === "contain" ? Image.PreserveAspectFit
                            : (win.fillValue === "stretch" ? Image.Stretch : Image.PreserveAspectCrop)
                        width: parent.width
                        height: 132
                        radius: Math.min(16, Math.max(0, win.radiusValue / 3))
                        color: Theme.glassSoft
                        border.width: 1
                        border.color: Theme.glassBorder
                        clip: true

                        Image {
                            anchors.fill: parent
                            visible: !previewBox.previewGif && win.srcValue !== ""
                            source: !previewBox.previewGif && win.srcValue !== "" ? win.toUrl(win.srcValue) : ""
                            sourceSize.width: 560
                            sourceSize.height: 280
                            fillMode: previewBox.previewFill
                            opacity: win.opacityValue
                            asynchronous: true
                            cache: false
                            smooth: true
                        }

                        AnimatedImage {
                            anchors.fill: parent
                            visible: previewBox.previewGif && win.srcValue !== ""
                            source: previewBox.previewGif && win.srcValue !== "" ? win.toUrl(win.srcValue) : ""
                            fillMode: previewBox.previewFill
                            opacity: win.opacityValue
                            playing: visible
                            cache: false
                            smooth: true
                        }

                        Column {
                            anchors.centerIn: parent
                            spacing: 5
                            visible: win.srcValue === ""
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: "image"
                                font.family: Config.options.appearance.iconFontFamily
                                font.pixelSize: 26
                                color: Theme.glassTextMuted
                            }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: "Elige una imagen de la galería"
                                color: Theme.glassTextMuted
                                font.family: Config.options.appearance.fontFamily
                                font.pixelSize: 9
                            }
                        }
                    }

                    Text {
                        width: parent.width
                        text: win.srcValue !== "" ? win.baseName(win.srcValue) : "Sin imagen asignada"
                        color: win.srcValue !== "" ? Theme.glassText : Theme.glassTextMuted
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 10
                        font.weight: Font.DemiBold
                        elide: Text.ElideMiddle
                    }
                    Text {
                        width: parent.width
                        text: win.srcValue !== "" ? win.shortPath(win.srcValue) : "Haz clic en una miniatura para aplicarla al widget"
                        color: Theme.glassTextMuted
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 8
                        elide: Text.ElideMiddle
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                    }

                    LabelSlider {
                        label: "Opacidad"
                        value: win.opacityValue
                        from: 0.1
                        to: 1.0
                        suffix: ""
                        decimals: 2
                        onMoved: value => win.setOpacity(value)
                    }

                    LabelSlider {
                        label: "Radio / forma"
                        value: Math.min(win.radiusValue, 120)
                        from: 0
                        to: 120
                        suffix: " px"
                        onMoved: value => win.setRadius(Math.round(value))
                    }

                    Row {
                        width: parent.width
                        spacing: 5

                        Repeater {
                            model: [
                                { label: "Tarjeta", r: 18 },
                                { label: "Pastilla", r: 34 },
                                { label: "Círculo", r: 999 },
                                { label: "Recta", r: 0 }
                            ]
                            delegate: Rectangle {
                                id: shapeChip
                                required property var modelData
                                readonly property bool active: shapeChip.modelData.r === 999
                                    ? win.radiusValue >= 500
                                    : Math.round(win.radiusValue) === shapeChip.modelData.r
                                width: (side.width - 26 - 15) / 4
                                height: 27
                                radius: 9
                                color: shapeChip.active ? Theme.mint : (shapeArea.containsMouse ? Theme.glassCardHover : Theme.glassSoft)
                                border.width: 1
                                border.color: shapeChip.active ? "transparent" : Theme.glassBorder
                                Text {
                                    anchors.centerIn: parent
                                    text: shapeChip.modelData.label
                                    color: shapeChip.active ? Theme.mintText : Theme.glassTextSecondary
                                    font.family: Config.options.appearance.fontFamily
                                    font.pixelSize: 8
                                    font.weight: Font.DemiBold
                                }
                                MouseArea {
                                    id: shapeArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: win.setRadius(shapeChip.modelData.r)
                                }
                            }
                        }
                    }

                    Text {
                        text: "Ajuste de la imagen"
                        color: Theme.glassTextSecondary
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 9
                        font.weight: Font.DemiBold
                    }

                    Row {
                        width: parent.width
                        spacing: 6

                        Repeater {
                            model: [
                                { label: "Cubrir", value: "cover", glyph: "crop_free" },
                                { label: "Contener", value: "contain", glyph: "fit_screen" },
                                { label: "Estirar", value: "stretch", glyph: "open_in_full" }
                            ]
                            delegate: Rectangle {
                                id: fillChip
                                required property var modelData
                                readonly property bool active: win.fillValue === fillChip.modelData.value
                                width: (side.width - 26 - 12) / 3
                                height: 46
                                radius: 11
                                color: fillChip.active ? Theme.mint : (fillArea.containsMouse ? Theme.glassCardHover : Theme.glassSoft)
                                border.width: 1
                                border.color: fillChip.active ? "transparent" : Theme.glassBorder
                                Column {
                                    anchors.centerIn: parent
                                    spacing: 1
                                    Text {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        text: fillChip.modelData.glyph
                                        font.family: Config.options.appearance.iconFontFamily
                                        font.pixelSize: 16
                                        color: fillChip.active ? Theme.mintText : Theme.mint
                                    }
                                    Text {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        text: fillChip.modelData.label
                                        color: fillChip.active ? Theme.mintText : Theme.glassTextSecondary
                                        font.family: Config.options.appearance.fontFamily
                                        font.pixelSize: 8
                                        font.weight: Font.DemiBold
                                    }
                                }
                                MouseArea {
                                    id: fillArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: win.setFill(fillChip.modelData.value)
                                }
                            }
                        }
                    }

                    Item { width: 1; height: 1 }

                    Row {
                        width: parent.width
                        spacing: 7

                        ToolBtn {
                            glyph: "hide_image"
                            label: "Quitar"
                            danger: true
                            onActivated: win.clearImage()
                        }

                        ToolBtn {
                            glyph: "check"
                            label: "Listo"
                            accent: true
                            onActivated: UiState.closeImagePicker()
                        }
                    }
                }
            }
        }
    }
}
