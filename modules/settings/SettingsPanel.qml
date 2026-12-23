pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import qs.config
import qs.services
import qs.modules.bar.island

Rectangle {
    id: root

    property string tab: UiState.settingsTab || "system"

    readonly property var tabs: [
        { id: "system", label: "Sistema", glyph: "monitor_heart" },
        { id: "appearance", label: "Apariencia", glyph: "palette" },
        { id: "desktop", label: "Escritorio", glyph: "wallpaper" },
        { id: "notifications", label: "Notificaciones", glyph: "notifications" },
        { id: "widgets", label: "Widgets", glyph: "widgets" },
        { id: "profiles", label: "Perfiles", glyph: "person" },
        { id: "services", label: "Servicios", glyph: "extension" },
        { id: "lock", label: "Bloqueo", glyph: "lock" }
    ]

    readonly property var profiles: [
        { id: "Kritteria", color: "#66e3cf", desc: "Menta clásica del mockup" },
        { id: "Ámbar", color: "#ffc66d", desc: "Cálido y luminoso" },
        { id: "Lavanda", color: "#b9a5ff", desc: "Suave y expresivo" },
        { id: "Océano", color: "#6fc8ff", desc: "Azul frío y limpio" },
        { id: "Rosa", color: "#ff9bc2", desc: "Rosa pastel" }
    ]

    radius: 26
    color: Theme.glass
    border.width: 1
    border.color: Theme.glassBorderStrong
    clip: true

    onTabChanged: UiState.settingsTab = root.tab

    Connections {
        target: UiState
        function onSettingsTabChanged() {
            if (UiState.settingsTab !== root.tab)
                root.tab = UiState.settingsTab
        }
    }

    // ---------- componentes reutilizables ----------
    component SectionTitle: Row {
        id: secTitle
        required property string glyph
        required property string label
        spacing: 8
        Rectangle {
            width: 28
            height: 28
            radius: 9
            color: Theme.mintSoft
            Text {
                anchors.centerIn: parent
                text: secTitle.glyph
                font.family: Config.options.appearance.iconFontFamily
                font.pixelSize: 16
                color: Theme.mint
            }
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: secTitle.label
            color: Theme.glassText
            font.family: Config.options.appearance.fontFamily
            font.pixelSize: 13
            font.weight: Font.DemiBold
        }
    }

    component SwitchRow: Rectangle {
        id: swRow
        required property string title
        property string subtitle: ""
        property bool checked: false
        signal toggled()

        width: parent ? parent.width : 300
        height: 46
        radius: 13
        color: swArea.containsMouse ? Theme.glassCardHover : "transparent"

        Column {
            anchors.left: parent.left
            anchors.leftMargin: 6
            anchors.right: toggle.left
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1
            Text {
                width: parent.width
                text: swRow.title
                color: Theme.glassText
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 11
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }
            Text {
                width: parent.width
                visible: swRow.subtitle !== ""
                text: swRow.subtitle
                color: Theme.glassTextMuted
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 9
                elide: Text.ElideRight
            }
        }

        Rectangle {
            id: toggle
            anchors.right: parent.right
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            width: 42
            height: 24
            radius: 12
            color: swRow.checked ? Theme.mint : Qt.rgba(1, 1, 1, 0.13)
            border.width: 1
            border.color: swRow.checked ? "transparent" : Theme.glassBorder

            Behavior on color { ColorAnimation { duration: 140 } }

            Rectangle {
                width: 18
                height: 18
                radius: 9
                y: 3
                x: swRow.checked ? 21 : 3
                color: swRow.checked ? Theme.mintText : Theme.glassTextSecondary
                Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
            }
        }

        MouseArea {
            id: swArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: swRow.toggled()
        }
    }

    component LabeledSlider: Item {
        id: slRoot
        required property string label
        property real value: 0
        property real from: 0
        property real to: 1
        property string suffix: ""
        property int decimals: 0
        signal moved(real value)

        width: parent ? parent.width : 300
        implicitHeight: 44

        function fmt(v) {
            return (root.decimals > 0 ? Number(v).toFixed(root.decimals) : String(Math.round(v))) + root.suffix
        }

        Row {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            spacing: 6
            Text {
                width: parent.width - valuePill.width - 6
                text: slRoot.label
                color: Theme.glassTextSecondary
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 10
            }
            Rectangle {
                id: valuePill
                width: 54
                height: 20
                radius: 8
                color: Theme.glassSoft
                Text {
                    anchors.centerIn: parent
                    text: slRoot.fmt(slRoot.value)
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
            from: slRoot.from
            to: slRoot.to

            Binding on value {
                value: slRoot.value
                when: !slider.pressed
                restoreMode: Binding.RestoreBindingOrValue
            }

            onMoved: slRoot.moved(slider.value)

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

    component ActionButton: Rectangle {
        id: act
        required property string glyph
        required property string label
        property bool accent: false
        property bool alert: false
        signal activated()

        width: 150
        height: 58
        radius: 14
        color: act.accent ? Theme.mint
            : (actArea.containsMouse ? Theme.glassCardHover : Theme.glassCard)
        border.width: 1
        border.color: act.accent ? "transparent" : Theme.glassBorder

        Behavior on color { ColorAnimation { duration: 130 } }

        Row {
            anchors.centerIn: parent
            spacing: 7
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: act.glyph
                font.family: Config.options.appearance.iconFontFamily
                font.pixelSize: 18
                color: act.accent ? Theme.mintText : (act.alert ? Theme.dangerGlass : Theme.mint)
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: act.label
                color: act.accent ? Theme.mintText : Theme.glassText
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 10
                font.weight: Font.DemiBold
            }
        }

        MouseArea {
            id: actArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: act.activated()
        }
    }

    // ---------- cabecera ----------
    Row {
        id: header
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 18
        height: 44
        spacing: 11

        Rectangle {
            width: 40
            height: 40
            radius: 13
            color: Theme.mint
            anchors.verticalCenter: parent.verticalCenter
            Text {
                anchors.centerIn: parent
                text: "settings"
                font.family: Config.options.appearance.iconFontFamily
                font.pixelSize: 22
                color: Theme.mintText
            }
        }
        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 40 - closeHeader.width - 24
            spacing: 1
            Text {
                text: "Ajustes de Kritteria"
                color: Theme.glassText
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 16
                font.weight: Font.Bold
            }
            Text {
                text: "Perfil " + Theme.profileName + " · apariencia, escritorio, widgets y sistema"
                color: Theme.glassTextSecondary
                font.family: Config.options.appearance.fontFamily
                font.pixelSize: 10
                elide: Text.ElideRight
                width: parent.width
            }
        }
        Rectangle {
            id: closeHeader
            width: 34
            height: 34
            radius: 12
            anchors.verticalCenter: parent.verticalCenter
            color: closeHeaderArea.containsMouse ? Theme.glassCardHover : Theme.glassCard
            border.width: 1
            border.color: Theme.glassBorder
            Text {
                anchors.centerIn: parent
                text: "close"
                font.family: Config.options.appearance.iconFontFamily
                font.pixelSize: 18
                color: Theme.glassTextSecondary
            }
            MouseArea {
                id: closeHeaderArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: UiState.closeSettings()
            }
        }
    }

    Rectangle {
        id: headerLine
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: header.bottom
        anchors.topMargin: 12
        height: 1
        color: Theme.glassBorder
    }

    // ---------- barra lateral ----------
    Rectangle {
        id: sidebar
        anchors.left: parent.left
        anchors.top: headerLine.bottom
        anchors.bottom: parent.bottom
        anchors.margins: 14
        anchors.leftMargin: 18
        width: 178
        radius: 18
        color: Qt.rgba(0.09, 0.11, 0.21, 0.62)
        border.width: 1
        border.color: Theme.glassBorder

        Column {
            anchors.fill: parent
            anchors.margins: 8
            spacing: 3

            Repeater {
                model: root.tabs
                delegate: Rectangle {
                    id: navItem
                    required property var modelData
                    readonly property bool active: root.tab === navItem.modelData.id
                    width: parent.width
                    height: 40
                    radius: 12
                    color: navItem.active ? Theme.mint : (navArea.containsMouse ? Theme.glassCardHover : "transparent")

                    Behavior on color { ColorAnimation { duration: 120 } }

                    Row {
                        anchors.left: parent.left
                        anchors.leftMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 9
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: navItem.modelData.glyph
                            font.family: Config.options.appearance.iconFontFamily
                            font.pixelSize: 17
                            color: navItem.active ? Theme.mintText : Theme.glassTextSecondary
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: navItem.modelData.label
                            color: navItem.active ? Theme.mintText : Theme.glassText
                            font.family: Config.options.appearance.fontFamily
                            font.pixelSize: 11
                            font.weight: navItem.active ? Font.Bold : Font.Medium
                        }
                    }

                    MouseArea {
                        id: navArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.tab = navItem.modelData.id
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 62
                radius: 13
                color: Theme.glassCard

                Column {
                    anchors.centerIn: parent
                    spacing: 2
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: LockState.userName
                        color: Theme.glassText
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "Kritteria v2 · Hyprland"
                        color: Theme.glassTextMuted
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 8
                    }
                }
            }
        }
    }

    // ---------- contenido ----------
    Flickable {
        id: flick
        anchors.left: sidebar.right
        anchors.leftMargin: 14
        anchors.right: parent.right
        anchors.rightMargin: 18
        anchors.top: headerLine.bottom
        anchors.topMargin: 14
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 14
        clip: true
        contentWidth: width
        contentHeight: loader.item ? loader.item.implicitHeight + 10 : 0
        boundsBehavior: Flickable.StopAtBounds

        Loader {
            id: loader
            width: flick.width - 8
            sourceComponent: {
                switch (root.tab) {
                    case "appearance": return appearanceTab
                    case "desktop": return desktopTab
                    case "notifications": return notificationsTab
                    case "widgets": return widgetsTab
                    case "profiles": return profilesTab
                    case "services": return servicesTab
                    case "lock": return lockTab
                    default: return systemTab
                }
            }
        }
    }

    // ====================== Sistema ======================
    Component {
        id: systemTab
        Column {
            width: loader.width
            spacing: 12

            Rectangle {
                width: parent.width
                height: sysNetCol.implicitHeight + 28
                radius: 18
                color: Theme.glassCard
                border.width: 1
                border.color: Theme.glassBorder
                Column {
                    id: sysNetCol
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 10
                    SectionTitle { glyph: "wifi"; label: "Red y conexiones" }
                    Row {
                        width: parent.width
                        spacing: 10
                        QuickToggle {
                            width: (parent.width - 10) / 2
                            icon: NetworkService.icon
                            title: "Wi-Fi"
                            subtitle: !NetworkService.wifiEnabled ? "Desactivado" : NetworkService.connected ? NetworkService.networkName : "Sin conexión"
                            active: NetworkService.wifiEnabled
                            onToggled: {
                                const next = !NetworkService.wifiEnabled
                                NetworkService.toggleWifi()
                                ToastService.show(next ? "Wi-Fi activado" : "Wi-Fi desactivado", next ? "wifi" : "wifi_off")
                            }
                        }
                        QuickToggle {
                            width: (parent.width - 10) / 2
                            icon: "bluetooth"
                            title: "Bluetooth"
                            subtitle: !BluetoothService.enabled ? "Desactivado" : BluetoothService.connected ? BluetoothService.deviceName : "Sin dispositivos"
                            active: BluetoothService.enabled
                            onToggled: {
                                const next = !BluetoothService.enabled
                                BluetoothService.togglePower()
                                ToastService.show(next ? "Bluetooth activado" : "Bluetooth desactivado", "bluetooth")
                            }
                        }
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: sysSessionCol.implicitHeight + 28
                radius: 18
                color: Theme.glassCard
                border.width: 1
                border.color: Theme.glassBorder
                Column {
                    id: sysSessionCol
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 10
                    SectionTitle { glyph: "power_settings_new"; label: "Sesión y shell" }
                    Flow {
                        width: parent.width
                        spacing: 8
                        ActionButton {
                            width: (parent.width - 8) / 2
                            glyph: "restart_alt"
                            label: "Recargar Hyprland + QS"
                            onActivated: {
                                Quickshell.execDetached(["hyprctl", "reload"])
                                Quickshell.reload(true)
                            }
                        }
                        ActionButton {
                            width: (parent.width - 8) / 2
                            glyph: "swap_horiz"
                            label: "Cambiar de shell"
                            onActivated: Quickshell.execDetached(["bash", Quickshell.shellPath("scripts/switch-shell.sh")])
                        }
                        ActionButton {
                            width: (parent.width - 8) / 2
                            glyph: "lock"
                            label: "Bloquear pantalla"
                            onActivated: {
                                UiState.closeOverlays()
                                LockState.lock()
                            }
                        }
                        ActionButton {
                            width: (parent.width - 8) / 2
                            glyph: "logout"
                            label: "Menú de sesión"
                            alert: true
                            onActivated: {
                                UiState.closeSettings()
                                Quickshell.execDetached(["wlogout"])
                            }
                        }
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: sysAudioCol.implicitHeight + 28
                radius: 18
                color: Theme.glassCard
                border.width: 1
                border.color: Theme.glassBorder
                Column {
                    id: sysAudioCol
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 9
                    SectionTitle { glyph: "volume_up"; label: "Audio del sistema" }
                    IslandSlider {
                        width: parent.width
                        icon: AudioService.icon
                        value: AudioService.volume
                        from: 0
                        to: 1
                        onMoved: value => AudioService.setVolume(value)
                    }
                    IslandAppMixer { width: parent.width }
                }
            }

            Rectangle {
                width: parent.width
                height: sysInfoCol.implicitHeight + 28
                radius: 18
                color: Theme.glassCard
                border.width: 1
                border.color: Theme.glassBorder
                Column {
                    id: sysInfoCol
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 8
                    SectionTitle { glyph: "monitor_heart"; label: "Estado del sistema" }
                    Row {
                        width: parent.width
                        spacing: 10
                        Repeater {
                            model: [
                                { label: "CPU", value: SystemMonitorService.cpu + "%" },
                                { label: "RAM", value: SystemMonitorService.ram + "%" },
                                { label: "Disco", value: SystemMonitorService.disk + "%" }
                            ]
                            delegate: Rectangle {
                                id: statCard
                                required property var modelData
                                width: (sysInfoCol.width - 20) / 3
                                height: 54
                                radius: 13
                                color: Theme.glassSoft
                                Column {
                                    anchors.centerIn: parent
                                    spacing: 1
                                    Text {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        text: statCard.modelData?.value ?? ""
                                        color: Theme.mint
                                        font.family: Config.options.appearance.fontFamily
                                        font.pixelSize: 17
                                        font.weight: Font.Bold
                                    }
                                    Text {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        text: statCard.modelData?.label ?? ""
                                        color: Theme.glassTextSecondary
                                        font.family: Config.options.appearance.fontFamily
                                        font.pixelSize: 9
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // ====================== Apariencia ======================
    Component {
        id: appearanceTab
        Column {
            width: loader.width
            spacing: 12

            Rectangle {
                width: parent.width
                height: appCol.implicitHeight + 28
                radius: 18
                color: Theme.glassCard
                border.width: 1
                border.color: Theme.glassBorder
                Column {
                    id: appCol
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 9
                    SectionTitle { glyph: "opacity"; label: "Transparencia y bordes" }
                    LabeledSlider {
                        label: "Opacidad de la barra"
                        value: Config.options.appearance.barOpacity
                        from: 0.35
                        to: 1.0
                        suffix: ""
                        decimals: 2
                        onMoved: value => {
                            Config.options.appearance.barOpacity = value
                            ToastService.show("Opacidad de barra: " + Math.round(value * 100) + "%", "opacity")
                        }
                    }
                    LabeledSlider {
                        label: "Opacidad de las pill"
                        value: Config.options.appearance.pillOpacity
                        from: 0.35
                        to: 1.0
                        suffix: ""
                        decimals: 2
                        onMoved: value => {
                            Config.options.appearance.pillOpacity = value
                            ToastService.show("Opacidad de pill: " + Math.round(value * 100) + "%", "opacity")
                        }
                    }
                    LabeledSlider {
                        label: "Radio de esquinas"
                        value: Config.options.appearance.cornerRadius
                        from: 12
                        to: 32
                        suffix: " px"
                        onMoved: value => {
                            Config.options.appearance.cornerRadius = Math.round(value)
                            ToastService.show("Radio de esquinas: " + Math.round(value) + " px", "rounded_corner")
                        }
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: appColorCol.implicitHeight + 28
                radius: 18
                color: Theme.glassCard
                border.width: 1
                border.color: Theme.glassBorder
                Column {
                    id: appColorCol
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 9
                    SectionTitle { glyph: "palette"; label: "Perfil de color" }
                    Text {
                        width: parent.width
                        text: "El perfil activo es " + Theme.profileName + ". Cambia entre perfiles en la pestaña Perfiles."
                        color: Theme.glassTextSecondary
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 10
                        wrapMode: Text.WordWrap
                    }
                    Row {
                        spacing: 8
                        Repeater {
                            model: root.profiles
                            delegate: Rectangle {
                                id: swatch
                                required property var modelData
                                width: 32
                                height: 32
                                radius: 10
                                color: swatch.modelData.color
                                border.width: Theme.profileName === swatch.modelData.id ? 2 : 0
                                border.color: Theme.glassText
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        Config.options.appearance.profile = swatch.modelData.id
                                        ToastService.show("Perfil " + swatch.modelData.id + " aplicado", "palette")
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // ====================== Escritorio ======================
    Component {
        id: desktopTab
        Column {
            width: loader.width
            spacing: 12

            Rectangle {
                width: parent.width
                height: deskWallCol.implicitHeight + 28
                radius: 18
                color: Theme.glassCard
                border.width: 1
                border.color: Theme.glassBorder
                Column {
                    id: deskWallCol
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 9
                    SectionTitle { glyph: "wallpaper"; label: "Fondo de pantalla" }
                    WallpaperSection { width: parent.width }
                }
            }

            Rectangle {
                width: parent.width
                height: deskBehCol.implicitHeight + 28
                radius: 18
                color: Theme.glassCard
                border.width: 1
                border.color: Theme.glassBorder
                Column {
                    id: deskBehCol
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 4
                    SectionTitle { glyph: "tune"; label: "Escritorio y widgets" }
                    SwitchRow {
                        title: "Bloquear widgets de escritorio"
                        subtitle: "Desactiva el bloqueo para arrastrar, redimensionar o editar widgets"
                        checked: Config.options.desktop.widgetsLocked
                        onToggled: {
                            Config.options.desktop.widgetsLocked = !Config.options.desktop.widgetsLocked
                            ToastService.show(Config.options.desktop.widgetsLocked ? "Widgets bloqueados" : "Modo edición de widgets activado", Config.options.desktop.widgetsLocked ? "lock" : "edit")
                        }
                    }
                    Row {
                        spacing: 8
                        ActionButton {
                            width: (deskBehCol.width - 8) / 2
                            glyph: "edit"
                            label: Config.options.desktop.widgetsLocked ? "Editar widgets" : "Terminar edición"
                            accent: true
                            onActivated: {
                                Config.options.desktop.widgetsLocked = false
                                UiState.closeOverlays()
                                ToastService.show("Modo edición de widgets activado", "edit")
                            }
                        }
                        ActionButton {
                            width: (deskBehCol.width - 8) / 2
                            glyph: "widgets"
                            label: "Gestionar widgets"
                            onActivated: root.tab = "widgets"
                        }
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: deskDockCol.implicitHeight + 28
                radius: 18
                color: Theme.glassCard
                border.width: 1
                border.color: Theme.glassBorder
                Column {
                    id: deskDockCol
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 4
                    SectionTitle { glyph: "view_agenda"; label: "Dock inferior" }
                    SwitchRow {
                        title: "Activar dock"
                        subtitle: "Aplicaciones fijadas, apps activas y lanzador"
                        checked: Config.options.dock.enabled
                        onToggled: {
                            Config.options.dock.enabled = !Config.options.dock.enabled
                            ToastService.show(Config.options.dock.enabled ? "Dock activado" : "Dock desactivado", "view_agenda")
                        }
                    }
                    SwitchRow {
                        title: "Ocultar automáticamente"
                        subtitle: "Se retrae cuando no se usa o hay una app en primer plano"
                        checked: Config.options.dock.autoHide
                        onToggled: {
                            Config.options.dock.autoHide = !Config.options.dock.autoHide
                            ToastService.show(Config.options.dock.autoHide ? "Dock auto-ocultable" : "Dock siempre visible", "view_agenda")
                        }
                    }
                }
            }
        }
    }

    // ====================== Notificaciones ======================
    Component {
        id: notificationsTab
        Column {
            width: loader.width
            spacing: 12

            Rectangle {
                width: parent.width
                height: notifCol.implicitHeight + 28
                radius: 18
                color: Theme.glassCard
                border.width: 1
                border.color: Theme.glassBorder
                Column {
                    id: notifCol
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 8
                    SectionTitle { glyph: "notifications"; label: "Notificaciones emergentes" }
                    SwitchRow {
                        title: "Mostrar popups"
                        subtitle: "Emergen bajo la isla y luego quedan en la bandeja"
                        checked: Config.options.notifications.popups
                        onToggled: {
                            Config.options.notifications.popups = !Config.options.notifications.popups
                            ToastService.show(Config.options.notifications.popups ? "Popups activados" : "Popups desactivados", "notifications")
                        }
                    }
                    LabeledSlider {
                        label: "Duración del aviso"
                        value: Config.options.notifications.duration / 1000
                        from: 1.5
                        to: 10
                        suffix: " s"
                        decimals: 1
                        onMoved: value => {
                            Config.options.notifications.duration = Math.round(value * 1000)
                            ToastService.show("Duración de avisos: " + value.toFixed(1) + " s", "timer")
                        }
                    }
                    Row {
                        spacing: 8
                        ActionButton {
                            width: (notifCol.width - 8) / 2
                            glyph: "notifications_active"
                            label: "Probar notificación"
                            accent: true
                            onActivated: {
                                Quickshell.execDetached(["notify-send", "-a", "Kritteria", "Prueba de Kritteria v2", "Las notificaciones emergen bajo la isla y se guardan en la bandeja."])
                                ToastService.show("Notificación de prueba enviada", "notifications")
                            }
                        }
                        ActionButton {
                            width: (notifCol.width - 8) / 2
                            glyph: "notifications_off"
                            label: "Descartar todas"
                            onActivated: {
                                NotificationService.dismissAll()
                                ToastService.show("Notificaciones descartadas", "notifications_off")
                            }
                        }
                    }
                }
            }
        }
    }

    // ====================== Widgets ======================
    Component {
        id: widgetsTab
        Column {
            width: loader.width
            spacing: 12

            Rectangle {
                width: parent.width
                height: widAddCol.implicitHeight + 28
                radius: 18
                color: Theme.glassCard
                border.width: 1
                border.color: Theme.glassBorder
                Column {
                    id: widAddCol
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 9
                    SectionTitle { glyph: "add_circle"; label: "Añadir widgets al escritorio" }
                    Flow {
                        width: parent.width
                        spacing: 8
                        ActionButton { width: (parent.width - 24) / 4; glyph: "graphic_eq"; label: "Visualizador"; onActivated: { DesktopWidgets.add("cavaVisualizer"); ToastService.show("Widget visualizador añadido", "graphic_eq") } }
                        ActionButton { width: (parent.width - 24) / 4; glyph: "lyrics"; label: "Lyrica"; accent: true; onActivated: { DesktopWidgets.add("lyrics"); ToastService.show("Widget Lyrica añadido", "lyrics") } }
                        ActionButton { width: (parent.width - 24) / 4; glyph: "image"; label: "Imagen / GIF"; onActivated: { DesktopWidgets.add("imageWidget"); ToastService.show("Widget de imagen añadido", "image") } }
                        ActionButton { width: (parent.width - 24) / 4; glyph: "monitor_heart"; label: "Sistema"; onActivated: { DesktopWidgets.add("systemGauge"); ToastService.show("Widget de sistema añadido", "monitor_heart") } }
                    }
                    Text {
                        width: parent.width
                        text: "Los widgets nuevos aparecen en el escritorio. Activa el modo edición para arrastrarlos, redimensionarlos o abrir el gestor de imágenes."
                        color: Theme.glassTextMuted
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 9
                        wrapMode: Text.WordWrap
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: widListCol.implicitHeight + 28
                radius: 18
                color: Theme.glassCard
                border.width: 1
                border.color: Theme.glassBorder
                Column {
                    id: widListCol
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 8
                    SectionTitle { glyph: "widgets"; label: "Widgets actuales (" + DesktopWidgets.widgets.length + ")" }
                    Text {
                        visible: DesktopWidgets.widgets.length === 0
                        width: parent.width
                        text: "No hay widgets en el escritorio."
                        color: Theme.glassTextMuted
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 10
                    }
                    Repeater {
                        model: DesktopWidgets.widgets
                        delegate: Rectangle {
                            id: widRow
                            required property var modelData
                            readonly property string kindLabel: {
                                switch (widRow.modelData.type) {
                                    case "lyrics": return "Lyrica"
                                    case "cavaVisualizer": return "Visualizador CAVA"
                                    case "imageWidget": return "Imagen / GIF"
                                    case "systemGauge": return "Sistema (CPU/RAM/Disco)"
                                    default: return String(widRow.modelData.type)
                                }
                            }
                            readonly property string glyph: {
                                switch (widRow.modelData.type) {
                                    case "lyrics": return "lyrics"
                                    case "cavaVisualizer": return "graphic_eq"
                                    case "imageWidget": return "image"
                                    case "systemGauge": return "monitor_heart"
                                    default: return "widgets"
                                }
                            }

                            width: widListCol.width
                            height: 44
                            radius: 12
                            color: Theme.glassSoft

                            Row {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                anchors.rightMargin: 6
                                spacing: 8

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: widRow.glyph
                                    font.family: Config.options.appearance.iconFontFamily
                                    font.pixelSize: 17
                                    color: Theme.mint
                                }
                                Column {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width - 28 - actionBtn.width - 34
                                    spacing: 1
                                    Text {
                                        width: parent.width
                                        text: widRow.kindLabel
                                        color: Theme.glassText
                                        font.family: Config.options.appearance.fontFamily
                                        font.pixelSize: 11
                                        font.weight: Font.DemiBold
                                        elide: Text.ElideRight
                                    }
                                    Text {
                                        width: parent.width
                                        text: widRow.modelData.id + " · x:" + Math.round(widRow.modelData.x) + " y:" + Math.round(widRow.modelData.y) + " · " + Math.round(widRow.modelData.w) + "×" + Math.round(widRow.modelData.h)
                                        color: Theme.glassTextMuted
                                        font.family: Config.options.appearance.fontFamily
                                        font.pixelSize: 8
                                        elide: Text.ElideRight
                                    }
                                }
                                Rectangle {
                                    id: actionBtn
                                    visible: widRow.modelData.type === "imageWidget"
                                    width: visible ? 74 : 0
                                    height: 26
                                    anchors.verticalCenter: parent.verticalCenter
                                    radius: 9
                                    color: actionArea.containsMouse ? Theme.mint : Theme.glassCard
                                    Text {
                                        anchors.centerIn: parent
                                        text: "Elegir imagen"
                                        color: actionArea.containsMouse ? Theme.mintText : Theme.mint
                                        font.family: Config.options.appearance.fontFamily
                                        font.pixelSize: 8
                                        font.weight: Font.DemiBold
                                    }
                                    MouseArea {
                                        id: actionArea
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: UiState.openImagePicker(widRow.modelData.id)
                                    }
                                }
                                Rectangle {
                                    width: 26
                                    height: 26
                                    anchors.verticalCenter: parent.verticalCenter
                                    radius: 9
                                    color: delArea.containsMouse ? Qt.rgba(Theme.danger.r, Theme.danger.g, Theme.danger.b, 0.2) : "transparent"
                                    Text {
                                        anchors.centerIn: parent
                                        text: "delete"
                                        font.family: Config.options.appearance.iconFontFamily
                                        font.pixelSize: 16
                                        color: delArea.containsMouse ? Theme.dangerGlass : Theme.glassTextMuted
                                    }
                                    MouseArea {
                                        id: delArea
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            DesktopWidgets.remove(widRow.modelData.id)
                                            ToastService.show("Widget eliminado", "delete")
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // ====================== Perfiles ======================
    Component {
        id: profilesTab
        Column {
            width: loader.width
            spacing: 12

            Rectangle {
                width: parent.width
                height: profCol.implicitHeight + 28
                radius: 18
                color: Theme.glassCard
                border.width: 1
                border.color: Theme.glassBorder
                Column {
                    id: profCol
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 9
                    SectionTitle { glyph: "person"; label: "Perfiles de color" }
                    Text {
                        width: parent.width
                        text: "Elige el acento de Kritteria. Se aplica al instante en barra, isla, dock, ajustes y widgets."
                        color: Theme.glassTextSecondary
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 10
                        wrapMode: Text.WordWrap
                    }
                    Grid {
                        width: parent.width
                        columns: 2
                        spacing: 9
                        Repeater {
                            model: root.profiles
                            delegate: Rectangle {
                                id: profCard
                                required property var modelData
                                readonly property bool active: Theme.profileName === profCard.modelData.id
                                width: (parent.width - 9) / 2
                                height: 74
                                radius: 15
                                color: profCard.active ? Qt.rgba(Theme.mint.r, Theme.mint.g, Theme.mint.b, 0.13) : Theme.glassSoft
                                border.width: 1
                                border.color: profCard.active ? Theme.mint : Theme.glassBorder

                                Behavior on color { ColorAnimation { duration: 130 } }

                                Row {
                                    anchors.fill: parent
                                    anchors.margins: 12
                                    spacing: 11
                                    Rectangle {
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: 38
                                        height: 38
                                        radius: 13
                                        color: profCard.modelData.color
                                        Text {
                                            anchors.centerIn: parent
                                            visible: profCard.active
                                            text: "check"
                                            font.family: Config.options.appearance.iconFontFamily
                                            font.pixelSize: 20
                                            color: "#062a29"
                                        }
                                    }
                                    Column {
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: parent.width - 52
                                        spacing: 2
                                        Text {
                                            text: profCard.modelData.id
                                            color: Theme.glassText
                                            font.family: Config.options.appearance.fontFamily
                                            font.pixelSize: 12
                                            font.weight: Font.DemiBold
                                        }
                                        Text {
                                            width: parent.width
                                            text: profCard.modelData.desc
                                            color: Theme.glassTextSecondary
                                            font.family: Config.options.appearance.fontFamily
                                            font.pixelSize: 9
                                            elide: Text.ElideRight
                                        }
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        Config.options.appearance.profile = profCard.modelData.id
                                        ToastService.show("Perfil " + profCard.modelData.id + " aplicado", "palette")
                                    }
                                }
                            }
                        }
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: profThemeCol.implicitHeight + 28
                radius: 18
                color: Theme.glassCard
                border.width: 1
                border.color: Theme.glassBorder
                Column {
                    id: profThemeCol
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 8
                    SectionTitle { glyph: "auto_awesome"; label: "Tema dinámico de wallpaper" }
                    Text {
                        width: parent.width
                        text: "Ruta: " + ((Config.options.appearance.themeFile ?? "") !== "" ? Config.options.appearance.themeFile : "colors.json de skwd-wall-v2")
                        color: Theme.glassTextSecondary
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 9
                        elide: Text.ElideMiddle
                    }
                    ActionButton {
                        width: (parent.width - 8) / 2
                        glyph: "restart_alt"
                        label: "Volver al tema automático"
                        onActivated: {
                            Config.options.appearance.themeFile = ""
                            WallpaperService.retheme()
                            ToastService.show("Tema dinámico restablecido", "auto_awesome")
                        }
                    }
                }
            }
        }
    }

    // ====================== Servicios ======================
    Component {
        id: servicesTab
        Column {
            width: loader.width
            spacing: 12

            Rectangle {
                width: parent.width
                height: servQuickCol.implicitHeight + 28
                radius: 18
                color: Theme.glassCard
                border.width: 1
                border.color: Theme.glassBorder
                Column {
                    id: servQuickCol
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 9
                    SectionTitle { glyph: "extension"; label: "Servicios del shell" }
                    Flow {
                        width: parent.width
                        spacing: 8
                        ActionButton { width: (parent.width - 8) / 2; glyph: "wallpaper"; label: "Selector de wallpaper"; accent: true; onActivated: WallpaperService.picker() }
                        ActionButton { width: (parent.width - 8) / 2; glyph: "tune"; label: "Mezclador de wallpaper"; onActivated: WallpaperService.mixer() }
                        ActionButton { width: (parent.width - 8) / 2; glyph: "shuffle"; label: "Wallpaper aleatorio"; onActivated: { WallpaperService.random(); ToastService.show("Cambiando wallpaper…", "wallpaper") } }
                        ActionButton { width: (parent.width - 8) / 2; glyph: "screenshot_region"; label: "Captura por región"; onActivated: { UiState.closeOverlays(); ScreenshotService.start() } }
                        ActionButton { width: (parent.width - 8) / 2; glyph: "grid_view"; label: "Abrir overview"; onActivated: { UiState.closeOverlays(); OverviewState.show() } }
                        ActionButton { width: (parent.width - 8) / 2; glyph: "qr_code_2"; label: "Abrir bandeja"; onActivated: UiState.openTray() }
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: servLyricsCol.implicitHeight + 28
                radius: 18
                color: Theme.glassCard
                border.width: 1
                border.color: Theme.glassBorder
                Column {
                    id: servLyricsCol
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 8
                    SectionTitle { glyph: "lyrics"; label: "Letras y reproductor" }
                    Text {
                        width: parent.width
                        text: "Estado del motor de letras: " + LyricsService.status
                        color: Theme.glassTextSecondary
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 10
                    }
                    Row {
                        spacing: 8
                        ActionButton { width: (servLyricsCol.width - 8) / 2; glyph: "refresh"; label: "Recargar letras"; onActivated: { LyricsService.reload(); ToastService.show("Recargando letras…", "lyrics") } }
                        ActionButton { width: (servLyricsCol.width - 8) / 2; glyph: "play_arrow"; label: "Probar demo"; onActivated: { LyricsService.startDemo(); UiState.closeOverlays(); ToastService.show("Demo de letras activada", "lyrics") } }
                    }
                }
            }
        }
    }

    // ====================== Bloqueo ======================
    Component {
        id: lockTab
        Column {
            width: loader.width
            spacing: 12

            Rectangle {
                width: parent.width
                height: lockCol.implicitHeight + 28
                radius: 18
                color: Theme.glassCard
                border.width: 1
                border.color: Theme.glassBorder
                Column {
                    id: lockCol
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 5
                    SectionTitle { glyph: "lock"; label: "Pantalla de bloqueo" }
                    SwitchRow {
                        title: "Fondo desenfocado"
                        subtitle: "Desenfoca el wallpaper actual tras el reloj y la tarjeta de contraseña"
                        checked: Config.options.lock.blur
                        onToggled: {
                            Config.options.lock.blur = !Config.options.lock.blur
                            ToastService.show(Config.options.lock.blur ? "Fondo de bloqueo desenfocado" : "Fondo de bloqueo nítido", "blur_on")
                        }
                    }
                    SwitchRow {
                        title: "Mostrar controles de medios"
                        subtitle: "Muestra la carátula/controles del reproductor activo en el bloqueo"
                        checked: Config.options.lock.showMedia
                        onToggled: {
                            Config.options.lock.showMedia = !Config.options.lock.showMedia
                            ToastService.show(Config.options.lock.showMedia ? "Medios visibles en bloqueo" : "Medios ocultos en bloqueo", "music_note")
                        }
                    }
                    Row {
                        spacing: 8
                        ActionButton {
                            width: (lockCol.width - 8) / 2
                            glyph: "lock"
                            label: "Bloquear ahora"
                            accent: true
                            onActivated: {
                                UiState.closeOverlays()
                                LockState.lock()
                            }
                        }
                        ActionButton {
                            width: (lockCol.width - 8) / 2
                            glyph: "info"
                            label: "Usuario: " + LockState.userName
                            onActivated: ToastService.show("Sesión de " + LockState.userName, "person")
                        }
                    }
                }
            }
        }
    }
}
