pragma ComponentBehavior: Bound

import QtQuick
import qs.config
import qs.services

// Widget de imagen / GIF: clic abre el gestor de imágenes; clic derecho alterna el ajuste.
Item {
    id: root

    property var config: ({})
    property bool editing: false

    property int liveRev: 0
    readonly property var entry: {
        root.liveRev
        DesktopWidgets.revision
        const found = DesktopWidgets.widgets.find(w => w && w.id === (root.config && root.config.id))
        return found || root.config || ({})
    }
    readonly property string src: String(root.entry.src ?? "")
    readonly property string srcUrl: {
        const raw = root.src
        if (raw === "")
            return ""
        if (/^[a-zA-Z][a-zA-Z0-9+.-]*:/.test(raw))
            return raw
        const parts = raw.split("/")
        return "file://" + parts.map((p, i) => i === 0 ? "" : encodeURIComponent(p)).join("/")
    }
    readonly property bool animatedSource: /\.gif$/i.test(root.src)
    readonly property real imageOpacity: root.entry.opacity !== undefined
        ? Math.max(0.05, Math.min(1, Number(root.entry.opacity)))
        : 1
    readonly property real cornerRadius: root.entry.radius !== undefined
        ? Math.max(0, Math.min(999, Number(root.entry.radius)))
        : 18
    readonly property string fillModeName: root.entry.fillMode ? String(root.entry.fillMode) : "cover"
    readonly property int fillModeValue: root.fillModeName === "contain"
        ? Image.PreserveAspectFit
        : (root.fillModeName === "stretch" ? Image.Stretch : Image.PreserveAspectCrop)
    readonly property bool loadFailed: root.animatedSource
        ? anim.status === Image.Error
        : img.status === Image.Error

    function cycleFillMode() {
        const modes = ["cover", "contain", "stretch"]
        const i = modes.indexOf(root.fillModeName)
        const next = modes[(i + 1) % modes.length]
        if (root.config && root.config.id)
            DesktopWidgets.setWidgetFields(root.config.id, { fillMode: next })
        ToastService.show("Ajuste de imagen: " + (next === "cover" ? "Cubrir" : next === "contain" ? "Contener" : "Estirar"), "image")
    }

    function picker() {
        if (root.config && root.config.id)
            UiState.openImagePicker(root.config.id)
    }

    Rectangle {
        anchors.fill: parent
        radius: Math.min(root.cornerRadius, Math.min(width, height) / 2)
        color: Theme.glassCard
        border.width: 1
        border.color: root.editing ? Qt.rgba(Theme.mint.r, Theme.mint.g, Theme.mint.b, 0.65) : Theme.glassBorderStrong
        clip: true

        Image {
            id: img
            anchors.fill: parent
            visible: !root.animatedSource && root.src !== "" && status !== Image.Error
            source: !root.animatedSource && root.srcUrl !== "" ? root.srcUrl : ""
            sourceSize.width: Math.min(1600, Math.max(1, Math.round(parent.width * 2)))
            sourceSize.height: Math.min(1600, Math.max(1, Math.round(parent.height * 2)))
            fillMode: root.fillModeValue
            opacity: root.imageOpacity
            asynchronous: true
            cache: false
            smooth: true
            mipmap: true

            Behavior on opacity { NumberAnimation { duration: 140 } }
        }

        AnimatedImage {
            id: anim
            anchors.fill: parent
            visible: root.animatedSource && root.src !== "" && status !== Image.Error
            source: root.animatedSource && root.srcUrl !== "" ? root.srcUrl : ""
            fillMode: root.fillModeValue
            opacity: root.imageOpacity
            playing: visible
            cache: false
            smooth: true

            Behavior on opacity { NumberAnimation { duration: 140 } }
        }

        // Placeholder si no hay imagen o falla la carga
        Column {
            anchors.centerIn: parent
            spacing: 7
            visible: root.src === "" || root.loadFailed

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 48
                height: 48
                radius: 16
                color: Theme.mintSoft
                Text {
                    anchors.centerIn: parent
                    text: root.loadFailed ? "broken_image" : "add_photo_alternate"
                    font.family: Config.options.appearance.iconFontFamily
                    font.pixelSize: 24
                    color: Theme.mint
                }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.loadFailed ? "No se pudo cargar la imagen" : "Imagen o GIF"
                color: Theme.glassText
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 12
                font.weight: Font.DemiBold
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.loadFailed ? "Clic para elegir otra" : "Clic para abrir el gestor de imágenes"
                color: Theme.glassTextMuted
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 9
            }
        }

        // Degradado inferior y chip de acción al pasar el cursor
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 46
            visible: root.src !== "" && !root.loadFailed && (imgHover.hovered || root.editing)
            opacity: visible ? 1 : 0
            gradient: Gradient {
                GradientStop { position: 0.0; color: "transparent" }
                GradientStop { position: 1.0; color: Qt.rgba(0.02, 0.03, 0.07, 0.72) }
            }

            Rectangle {
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.rightMargin: 10
                anchors.bottomMargin: 9
                width: chipRow.implicitWidth + 20
                height: 26
                radius: 13
                color: root.editing ? Theme.glass : Theme.mint

                Row {
                    id: chipRow
                    anchors.centerIn: parent
                    spacing: 5
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.editing ? "tune" : "photo_library"
                        font.family: Config.options.appearance.iconFontFamily
                        font.pixelSize: 14
                        color: root.editing ? Theme.mint : Theme.mintText
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.editing
                            ? "Ajuste: " + (root.fillModeName === "cover" ? "Cubrir" : root.fillModeName === "contain" ? "Contener" : "Estirar")
                            : "Cambiar imagen"
                        color: root.editing ? Theme.glassText : Theme.mintText
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 9
                        font.weight: Font.DemiBold
                    }
                }
            }
        }
    }

    Connections {
        target: DesktopWidgets
        function onWidgetUpdated(id) {
            if (root.config && id === root.config.id)
                root.liveRev++
        }
    }

    HoverHandler {
        id: imgHover
        enabled: !root.editing
    }

    MouseArea {
        anchors.fill: parent
        enabled: !root.editing
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => {
            if (mouse.button === Qt.LeftButton)
                root.picker()
            else
                root.cycleFillMode()
        }
    }
}
