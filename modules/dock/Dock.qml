pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.config
import qs.services

// Dock inferior estilo mockup: buscador, apps fijadas (reordenables),
// apps en ejecución con menú contextual (enfocar, cerrar, mover de espacio)
// y auto-ocultado con zona sensible en el borde inferior.
Scope {
    id: root

    required property var monitor

    readonly property bool focused: Hyprland.focusedMonitor?.name === monitor?.name
    readonly property bool enabled: Config.options.dock.enabled
    readonly property bool autoHide: Config.options.dock.autoHide

    readonly property bool fullscreen: {
        const wss = (Hyprland.workspaces && Hyprland.workspaces.values) ? Hyprland.workspaces.values : []
        return wss.some(ws => ws && ws.active && ws.toplevels && ws.toplevels.values
            && ws.toplevels.values.some(t => t && t.wayland && t.wayland.fullscreen))
    }

    readonly property var pinnedIds: Config.options.dock.pinnedApps || []
    readonly property var runningGroups: {
        const groups = []
        const clients = ClientsService.clients || []
        const pinned = root.pinnedIds
        for (const c of clients) {
            const id = c.appid || c.class || c.initialClass || ""
            if (id === "")
                continue
            if (pinned.some(pid => ClientsService.sameApp(id, pid)))
                continue
            let g = groups.find(x => ClientsService.sameApp(x.id, id))
            if (!g) {
                g = { id: id, clients: [] }
                groups.push(g)
            }
            g.clients.push(c)
        }
        return groups
    }
    readonly property var workspaceIds: {
        const count = Math.max(1, Config.options.bar.workspaceCount || 6)
        const ids = []
        for (let i = 1; i <= count; i++)
            ids.push(i)
        return ids
    }

    property bool revealed: false
    property int dragIndex: -1
    property int dragTargetIndex: -1
    property string menuAppId: ""
    property bool menuPinned: false
    property real menuX: 0
    readonly property bool menuOpen: root.menuAppId !== ""

    readonly property bool shown: root.enabled && root.focused && !root.fullscreen
        && !OverviewState.open && !UiState.modalOpen
        && (!root.autoHide || root.revealed || root.menuOpen)

    readonly property var iconAliases: ({
        "com.discord.libdiscord": "discord",
        "spotify-launcher": "spotify",
        "steam": "steam",
        "kitty": "kitty"
    })

    function entryFor(id) {
        return LauncherService.entryForId(id)
    }

    function iconSrc(id) {
        if (!id)
            return Quickshell.iconPath("application-x-executable", "")
        const entry = root.entryFor(id)
        const candidates = []
        if (entry && entry.icon && String(entry.icon).length > 0)
            candidates.push(String(entry.icon))
        if (root.iconAliases[id])
            candidates.push(root.iconAliases[id])
        candidates.push(String(id))
        for (const name of candidates) {
            const path = Quickshell.iconPath(name, "")
            if (path && path.length > 0)
                return path
        }
        return Quickshell.iconPath("application-x-executable", "")
    }

    function appName(id) {
        const entry = root.entryFor(id)
        if (entry && entry.name)
            return entry.name
        const map = {
            "com.discord.libdiscord": "Discord",
            "spotify-launcher": "Spotify",
            "steam": "Steam",
            "kitty": "Kitty"
        }
        return map[id] || id || "Aplicación"
    }

    function isRunning(id) {
        return ClientsService.clientsForApp(id).length > 0
    }

    function scheduleHide() {
        if (root.autoHide && !root.menuOpen)
            hideTimer.restart()
    }

    function activate(id) {
        if (!id)
            return
        if (ClientsService.focusApp(id))
            return
        const entry = root.entryFor(id)
        if (entry) {
            LauncherService.launch(entry)
        } else {
            Quickshell.execDetached([id])
        }
        root.scheduleHide()
    }

    function setPinned(list) {
        Config.options.dock.pinnedApps = list.slice()
    }

    function addPinned(id) {
        const list = root.pinnedIds.slice()
        if (list.indexOf(id) === -1)
            list.push(id)
        root.setPinned(list)
    }

    function removePinned(id) {
        root.setPinned(root.pinnedIds.filter(x => x !== id))
    }

    function movePinned(from, to) {
        if (from < 0 || to < 0 || from >= root.pinnedIds.length || to >= root.pinnedIds.length || from === to)
            return
        const list = root.pinnedIds.slice()
        const item = list.splice(from, 1)[0]
        list.splice(to, 0, item)
        root.setPinned(list)
        ToastService.show(root.appName(item) + " movida a la posición " + (to + 1), "swap_horiz")
    }

    function openMenu(appId, pinned, anchorItem) {
        root.menuAppId = appId
        root.menuPinned = pinned
        hideTimer.stop()
        if (anchorItem) {
            const p = anchorItem.mapToItem(dockBar.parent, anchorItem.width / 2, 0)
            root.menuX = p.x
        }
    }

    function closeMenu() {
        root.menuAppId = ""
        root.menuPinned = false
    }

    function moveToWorkspace(appId, ws) {
        const moved = ClientsService.moveAppToWorkspace(appId, ws)
        if (moved > 0) {
            ToastService.show(root.appName(appId) + " → espacio " + ws, "grid_view")
        } else if (LauncherService.launchId(appId, ws)) {
            ToastService.show(root.appName(appId) + " se abrirá en espacio " + ws, "open_in_new")
        } else {
            ToastService.show("No se pudo mover " + root.appName(appId), "error")
        }
        root.closeMenu()
        root.scheduleHide()
    }

    Timer {
        id: hideTimer
        interval: 650
        repeat: false
        onTriggered: {
            if (!root.menuOpen && !barHover.hovered)
                root.revealed = false
        }
    }

    // Zona sensible en el borde inferior para revelar el dock.
    PanelWindow {
        id: triggerWin

        screen: root.monitor
        visible: root.enabled && root.focused && root.autoHide
            && !root.fullscreen && !OverviewState.open && !UiState.modalOpen
        color: "transparent"

        anchors {
            bottom: true
            left: true
            right: true
        }
        implicitHeight: 6

        WlrLayershell.namespace: "kritteria:dock-trigger"
        WlrLayershell.layer: WlrLayer.Top
        exclusionMode: ExclusionMode.Ignore

        mask: Region { item: triggerArea }

        MouseArea {
            id: triggerArea
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.NoButton
            onEntered: {
                hideTimer.stop()
                root.revealed = true
            }
            onExited: root.scheduleHide()
        }
    }

    PanelWindow {
        id: dockWin

        screen: root.monitor
        visible: root.shown
        color: "transparent"

        anchors {
            bottom: true
            left: true
            right: true
        }
        implicitHeight: 340

        WlrLayershell.namespace: "kritteria:dock"
        WlrLayershell.layer: WlrLayer.Top
        exclusionMode: ExclusionMode.Ignore

        mask: Region {
            item: dockBar
            Region { item: contextMenu.visible ? contextMenu : null }
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            enabled: contextMenu.visible
            onClicked: root.closeMenu()
            z: 1
        }

        // ---------- barra del dock ----------
        Rectangle {
            id: dockBar
            x: Math.round((parent.width - width) / 2)
            y: parent.height - height - 14
            width: dockRow.implicitWidth + 20
            height: 64
            radius: 22
            color: Theme.glass
            border.width: 1
            border.color: Theme.glassBorderStrong
            z: 5

            Behavior on width { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

            HoverHandler {
                id: barHover
                onHoveredChanged: {
                    if (hovered)
                        hideTimer.stop()
                    else if (!root.menuOpen)
                        root.scheduleHide()
                }
            }

            Row {
                id: dockRow
                anchors.centerIn: parent
                spacing: 5

                // Buscador / lanzador
                Rectangle {
                    id: searchTile
                    anchors.verticalCenter: parent.verticalCenter
                    width: 40
                    height: 40
                    radius: 13
                    color: searchArea.containsMouse ? Theme.mint : Theme.mintSoft

                    Behavior on color { ColorAnimation { duration: 120 } }

                    Text {
                        anchors.centerIn: parent
                        text: "search"
                        font.family: Config.options.appearance.iconFontFamily
                        font.pixelSize: 21
                        color: searchArea.containsMouse ? Theme.mintText : Theme.mint
                    }

                    MouseArea {
                        id: searchArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.revealed = false
                            OverviewState.show()
                        }
                        ToolTip.visible: containsMouse
                        ToolTip.text: "Buscar aplicaciones (Overview)"
                        ToolTip.delay: 350
                    }
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 1
                    height: 30
                    color: Theme.glassBorder
                }

                // Apps fijadas (arrastrables para reordenar)
                Row {
                    id: pinnedRow
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4
                    visible: root.pinnedIds.length > 0

                    Repeater {
                        model: root.pinnedIds

                        delegate: Item {
                            id: pinCell
                            required property string modelData
                            required property int index

                            readonly property bool active: root.isRunning(pinCell.modelData)
                            readonly property bool dragging: root.dragIndex === pinCell.index
                            readonly property bool target: root.dragIndex >= 0
                                && root.dragTargetIndex === pinCell.index && root.dragIndex !== pinCell.index
                            readonly property string glyph: root.iconSrc(pinCell.modelData)

                            width: 44
                            height: 46
                            z: pinCell.dragging ? 20 : 1

                            Rectangle {
                                id: pinTile
                                x: 3
                                y: 0
                                width: 38
                                height: 38
                                radius: 12
                                color: pinCell.active && !pinCell.dragging
                                    ? Theme.mintSoft
                                    : (pinHover.hovered || pinCell.dragging ? Theme.glassCardHover : "transparent")
                                border.width: pinCell.target ? 2 : 0
                                border.color: Theme.mint
                                scale: pinCell.dragging ? 1.12 : (pinHover.hovered ? 1.06 : 1)

                                Behavior on color { ColorAnimation { duration: 110 } }
                                Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }

                                HoverHandler { id: pinHover }

                                Image {
                                    id: pinIcon
                                    anchors.centerIn: parent
                                    width: 25
                                    height: 25
                                    source: pinCell.glyph
                                    sourceSize.width: 64
                                    sourceSize.height: 64
                                    fillMode: Image.PreserveAspectFit
                                    smooth: true
                                    asynchronous: true
                                }
                                Rectangle {
                                    anchors.centerIn: parent
                                    visible: pinIcon.status === Image.Error
                                    width: 24
                                    height: 24
                                    radius: 8
                                    color: Theme.glassSoft
                                    Text {
                                        anchors.centerIn: parent
                                        text: "apps"
                                        font.family: Config.options.appearance.iconFontFamily
                                        font.pixelSize: 15
                                        color: Theme.mint
                                    }
                                }
                            }

                            Rectangle {
                                anchors.horizontalCenter: parent.horizontalCenter
                                y: 42
                                width: pinCell.active ? 14 : 0
                                height: 3
                                radius: 2
                                color: Theme.mint

                                Behavior on width { NumberAnimation { duration: 120 } }
                            }

                            MouseArea {
                                id: pinMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                preventStealing: true
                                cursorShape: pinCell.dragging ? Qt.ClosedHandCursor : Qt.PointingHandCursor

                                property real pressX: 0
                                property bool dragging: false

                                onPressed: mouse => {
                                    if (mouse.button === Qt.RightButton) {
                                        root.openMenu(pinCell.modelData, true, pinCell)
                                        return
                                    }
                                    pressX = mapToItem(pinnedRow, mouse.x, 0).x
                                    dragging = false
                                }
                                onPositionChanged: mouse => {
                                    if (!pressed || (pressedButtons & Qt.LeftButton) === 0)
                                        return
                                    const xNow = mapToItem(pinnedRow, mouse.x, 0).x
                                    if (!dragging && Math.abs(xNow - pressX) > 7) {
                                        dragging = true
                                        root.dragIndex = pinCell.index
                                    }
                                    if (dragging) {
                                        const pitch = 44 + pinnedRow.spacing
                                        const idx = Math.round((xNow - 22) / pitch)
                                        root.dragTargetIndex = Math.max(0, Math.min(root.pinnedIds.length - 1, idx))
                                    }
                                }
                                onReleased: mouse => {
                                    if (mouse.button === Qt.RightButton)
                                        return
                                    if (dragging) {
                                        root.movePinned(pinCell.index, root.dragTargetIndex)
                                    } else {
                                        root.activate(pinCell.modelData)
                                    }
                                    dragging = false
                                    root.dragIndex = -1
                                    root.dragTargetIndex = -1
                                }
                                onCanceled: {
                                    dragging = false
                                    root.dragIndex = -1
                                    root.dragTargetIndex = -1
                                }

                                ToolTip.visible: pinHover.hovered && !pinCell.dragging
                                ToolTip.text: root.appName(pinCell.modelData)
                                    + (pinCell.active ? " · abierta" : "")
                                    + " · clic derecho para opciones"
                                ToolTip.delay: 350
                            }
                        }
                    }
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 1
                    height: 30
                    visible: root.pinnedIds.length > 0 && root.runningGroups.length > 0
                    color: Theme.glassBorder
                }

                // Apps en ejecución no fijadas
                Row {
                    id: runningRow
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4
                    visible: root.runningGroups.length > 0

                    Repeater {
                        model: root.runningGroups

                        delegate: Item {
                            id: runCell
                            required property var modelData
                            required property int index

                            readonly property string appId: runCell.modelData ? runCell.modelData.id : ""
                            readonly property int windowCount: runCell.modelData ? runCell.modelData.clients.length : 0

                            width: 44
                            height: 46

                            Rectangle {
                                x: 3
                                y: 0
                                width: 38
                                height: 38
                                radius: 12
                                color: runHover.hovered ? Theme.glassCardHover : Theme.glassSoft

                                Behavior on color { ColorAnimation { duration: 110 } }

                                HoverHandler { id: runHover }

                                Image {
                                    id: runIcon
                                    anchors.centerIn: parent
                                    width: 25
                                    height: 25
                                    source: root.iconSrc(runCell.appId)
                                    sourceSize.width: 64
                                    sourceSize.height: 64
                                    fillMode: Image.PreserveAspectFit
                                    smooth: true
                                    asynchronous: true
                                }
                                Rectangle {
                                    anchors.centerIn: parent
                                    visible: runIcon.status === Image.Error
                                    width: 24
                                    height: 24
                                    radius: 8
                                    color: Theme.glassSoft
                                    Text {
                                        anchors.centerIn: parent
                                        text: "apps"
                                        font.family: Config.options.appearance.iconFontFamily
                                        font.pixelSize: 15
                                        color: Theme.mint
                                    }
                                }

                                Rectangle {
                                    anchors.right: parent.right
                                    anchors.top: parent.top
                                    anchors.rightMargin: 3
                                    anchors.topMargin: 3
                                    visible: runCell.windowCount > 1
                                    width: 14
                                    height: 14
                                    radius: 7
                                    color: Theme.mint
                                    Text {
                                        anchors.centerIn: parent
                                        text: runCell.windowCount
                                        color: Theme.mintText
                                        font.family: Config.options.appearance.fontFamily
                                        font.pixelSize: 7
                                        font.weight: Font.Bold
                                    }
                                }
                            }

                            Rectangle {
                                anchors.horizontalCenter: parent.horizontalCenter
                                y: 42
                                width: 14
                                height: 3
                                radius: 2
                                color: Theme.mint
                            }

                            MouseArea {
                                id: runMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                cursorShape: Qt.PointingHandCursor
                                onPressed: mouse => {
                                    if (mouse.button === Qt.RightButton)
                                        root.openMenu(runCell.appId, false, runCell)
                                }
                                onClicked: mouse => {
                                    if (mouse.button === Qt.LeftButton)
                                        root.activate(runCell.appId)
                                }

                                ToolTip.visible: runHover.hovered
                                ToolTip.text: root.appName(runCell.appId)
                                    + (runCell.windowCount > 1 ? " · " + runCell.windowCount + " ventanas" : "")
                                    + " · clic derecho para opciones"
                                ToolTip.delay: 350
                            }
                        }
                    }
                }
            }
        }

        // ---------- menú contextual ----------
        Rectangle {
            id: contextMenu
            visible: root.menuOpen
            z: 60
            width: 244
            height: menuCol.implicitHeight + 18
            radius: 17
            color: Theme.glass
            border.width: 1
            border.color: Theme.glassBorderStrong
            x: Math.max(12, Math.min(dockWin.width - width - 12, root.menuX - width / 2))
            y: dockBar.y - height - 10

            HoverHandler {
                id: menuHover
                onHoveredChanged: {
                    if (hovered) {
                        hideTimer.stop()
                    } else if (contextMenu.visible) {
                        root.closeMenu()
                        root.scheduleHide()
                    }
                }
            }

            component MenuEntry: Rectangle {
                id: entry
                required property string glyph
                required property string label
                property bool danger: false
                signal activated()

                width: menuCol.width
                height: 32
                radius: 10
                color: entryArea.containsMouse
                    ? (entry.danger ? Qt.rgba(Theme.danger.r, Theme.danger.g, Theme.danger.b, 0.2) : Theme.glassCardHover)
                    : "transparent"

                Behavior on color { ColorAnimation { duration: 100 } }

                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: 9
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: entry.glyph
                        font.family: Config.options.appearance.iconFontFamily
                        font.pixelSize: 16
                        color: entry.danger ? Theme.dangerGlass : Theme.mint
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: entry.label
                        color: entry.danger ? Theme.dangerGlass : Theme.glassText
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 10
                        font.weight: Font.DemiBold
                    }
                }

                MouseArea {
                    id: entryArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: entry.activated()
                }
            }

            Column {
                id: menuCol
                x: 9
                y: 9
                width: parent.width - 18
                spacing: 3

                // cabecera de la app
                Row {
                    width: parent.width
                    height: 42
                    spacing: 9

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 34
                        height: 34
                        radius: 11
                        color: Theme.glassSoft
                        Image {
                            anchors.centerIn: parent
                            width: 22
                            height: 22
                            source: root.iconSrc(root.menuAppId)
                            sourceSize.width: 56
                            sourceSize.height: 56
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                        }
                    }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 43
                        spacing: 1
                        Text {
                            width: parent.width
                            text: root.appName(root.menuAppId)
                            color: Theme.glassText
                            font.family: Config.options.appearance.fontFamily
                            font.pixelSize: 12
                            font.weight: Font.Bold
                            elide: Text.ElideRight
                        }
                        Text {
                            width: parent.width
                            text: {
                                const n = ClientsService.clientsForApp(root.menuAppId).length
                                if (n > 0)
                                    return "Abierta · " + n + (n === 1 ? " ventana" : " ventanas")
                                return root.menuPinned ? "Fijada en el dock" : "Sin ventanas abiertas"
                            }
                            color: Theme.glassTextMuted
                            font.family: Config.options.appearance.fontFamily
                            font.pixelSize: 8
                            elide: Text.ElideRight
                        }
                    }
                }

                Rectangle { width: parent.width; height: 1; color: Theme.glassBorder }

                MenuEntry {
                    visible: ClientsService.clientsForApp(root.menuAppId).length > 0
                    glyph: "center_focus_strong"
                    label: "Enfocar ventana"
                    onActivated: {
                        root.activate(root.menuAppId)
                        root.closeMenu()
                        root.scheduleHide()
                    }
                }
                MenuEntry {
                    visible: ClientsService.clientsForApp(root.menuAppId).length > 0
                    glyph: "close"
                    label: "Cerrar ventana"
                    danger: true
                    onActivated: {
                        const id = root.menuAppId
                        const n = ClientsService.closeApp(id)
                        ToastService.show(n > 0 ? root.appName(id) + " cerrada" : "No hay ventana que cerrar", "close")
                        root.closeMenu()
                        root.scheduleHide()
                    }
                }

                Rectangle { width: parent.width; height: 1; color: Theme.glassBorder }

                Row {
                    width: parent.width
                    height: 22
                    spacing: 5
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "grid_view"
                        font.family: Config.options.appearance.iconFontFamily
                        font.pixelSize: 13
                        color: Theme.mint
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Mover a espacio de trabajo"
                        color: Theme.glassTextSecondary
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 9
                        font.weight: Font.DemiBold
                    }
                }

                Grid {
                    width: parent.width
                    columns: 3
                    spacing: 4

                    Repeater {
                        model: root.workspaceIds

                        delegate: Rectangle {
                            id: wsBtn
                            required property int modelData
                            readonly property bool activeWorkspace: {
                                const wss = (Hyprland.workspaces && Hyprland.workspaces.values) ? Hyprland.workspaces.values : []
                                const w = wss.find(x => x && x.id === wsBtn.modelData)
                                return w ? !!w.active : false
                            }

                            width: (menuCol.width - 8) / 3
                            height: 28
                            radius: 9
                            color: wsArea.containsMouse ? Theme.mint
                                : (wsBtn.activeWorkspace ? Theme.mintSoft : Theme.glassCard)
                            border.width: 1
                            border.color: wsBtn.activeWorkspace ? Theme.mint : Theme.glassBorder

                            Behavior on color { ColorAnimation { duration: 100 } }

                            Text {
                                anchors.centerIn: parent
                                text: "Espacio " + wsBtn.modelData
                                color: wsArea.containsMouse ? Theme.mintText
                                    : (wsBtn.activeWorkspace ? Theme.mint : Theme.glassTextSecondary)
                                font.family: Config.options.appearance.fontFamily
                                font.pixelSize: 9
                                font.weight: Font.DemiBold
                            }

                            MouseArea {
                                id: wsArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.moveToWorkspace(root.menuAppId, wsBtn.modelData)
                            }
                        }
                    }
                }

                Rectangle { width: parent.width; height: 1; color: Theme.glassBorder }

                MenuEntry {
                    glyph: root.menuPinned ? "remove_circle_outline" : "push_pin"
                    label: root.menuPinned ? "Quitar del dock" : "Anclar al dock"
                    danger: root.menuPinned
                    onActivated: {
                        const id = root.menuAppId
                        if (root.menuPinned) {
                            root.removePinned(id)
                            ToastService.show(root.appName(id) + " quitada del dock", "remove_circle_outline")
                        } else {
                            root.addPinned(id)
                            ToastService.show(root.appName(id) + " anclada al dock", "push_pin")
                        }
                        root.closeMenu()
                        root.scheduleHide()
                    }
                }
            }
        }
    }
}
