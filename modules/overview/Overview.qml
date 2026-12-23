pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.config
import qs.services

// Overview estilo launcher / marketplace: búsqueda, apps recientes e instaladas,
// tarjetas de espacio de trabajo y arrastre de apps para abrirlas o moverlas.
Scope {
    id: root

    readonly property int workspaceCount: Math.max(1, Config.options.bar.workspaceCount || 6)
    readonly property var workspaceIds: {
        const ids = []
        for (let i = 1; i <= root.workspaceCount; i++)
            ids.push(i)
        return ids
    }

    function workspaceObj(id) {
        return (Hyprland.workspaces.values || []).find(w => w.id === id) || null
    }

    function isActiveWorkspace(id) {
        const w = root.workspaceObj(id)
        return w ? !!w.active : false
    }

    function workspaceClientCount(id) {
        const w = root.workspaceObj(id)
        return (w && w.toplevels) ? w.toplevels.values.length : 0
    }

    function workspaceTitles(id) {
        const w = root.workspaceObj(id)
        if (!w || !w.toplevels)
            return ""
        return w.toplevels.values
            .map(t => t.title || t.appId || "")
            .filter(s => s.length > 0)
            .slice(0, 2)
            .join(" · ")
    }

    function switchToWorkspace(id) {
        Hyprland.dispatch(Hyprland.usingLua
            ? "hl.dsp.focus({ workspace = " + id + " })"
            : "workspace " + id)
        OverviewState.close()
    }

    Variants {
        model: Quickshell.screens

        delegate: PanelWindow {
            id: panel

            required property var modelData

            readonly property var hmonitor: Hyprland.monitorFor(modelData)
            readonly property bool focused: hmonitor && Hyprland.focusedMonitor
                && hmonitor.id === Hyprland.focusedMonitor.id

            property string query: ""
            property string tab: "recent"

            readonly property var allApps: {
                const list = Array.from(DesktopEntries.applications.values)
                    .filter(e => e && !e.noDisplay && ((e.name || "").length > 0 || (e.id || "").length > 0))
                list.sort((a, b) => (a.name || a.id || "").localeCompare(b.name || b.id || "", "es"))
                return list
            }
            readonly property var recentApps: LauncherService.recentEntries()
            readonly property var sourceApps: panel.tab === "recent"
                ? (panel.recentApps.length > 0 ? panel.recentApps : panel.allApps)
                : panel.allApps
            readonly property var results: {
                const q = panel.query.trim().toLowerCase()
                if (q === "")
                    return panel.sourceApps
                return panel.sourceApps.filter(e => {
                    const hay = [e.name, e.genericName, e.comment, e.id, e.keywords]
                        .map(x => (x || "")).join(" ").toLowerCase()
                    return hay.indexOf(q) !== -1
                })
            }

            // Arrastre de apps hacia las tarjetas de espacio de trabajo.
            property var dragEntry: null
            property string dragAppId: ""
            property real dragX: 0
            property real dragY: 0
            property int hoverWorkspace: 0

            function workspaceAt(px, py) {
                if (panel.dragEntry === null || typeof wsGrid === "undefined" || wsGrid === null)
                    return 0
                const origin = wsGrid.mapToItem(container, 0, 0)
                const relX = px - origin.x
                const relY = py - origin.y
                if (relX < 0 || relY < 0 || relX > wsGrid.width || relY > wsGrid.height)
                    return 0
                const gap = 10
                const cardW = (wsGrid.width - gap) / 2
                const cardH = 116
                const col = Math.floor(relX / (cardW + gap))
                const row = Math.floor(relY / (cardH + gap))
                if (col < 0 || col > 1 || row < 0)
                    return 0
                const idx = row * 2 + col
                if (idx < 0 || idx >= root.workspaceIds.length)
                    return 0
                return root.workspaceIds[idx]
            }

            function launch(entry, workspace) {
                if (!entry)
                    return
                LauncherService.launch(entry, workspace)
                if (!workspace)
                    OverviewState.close()
            }

            function dropOnWorkspace(ws, entry) {
                if (!entry || !ws)
                    return
                const moved = ClientsService.moveAppToWorkspace(entry.id, ws)
                if (moved > 0) {
                    ToastService.show("Ventana movida al espacio " + ws, "grid_view")
                    panel.resetDrag()
                } else {
                    panel.resetDrag()
                    panel.launch(entry, ws)
                    ToastService.show((entry.name || entry.id) + " → espacio " + ws, "open_in_new")
                    OverviewState.close()
                }
            }

            function resetDrag() {
                panel.dragEntry = null
                panel.dragAppId = ""
                panel.hoverWorkspace = 0
            }

            screen: modelData
            visible: OverviewState.open && focused
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore

            WlrLayershell.namespace: "kritteria:overview"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }

            mask: Region {
                x: 0
                y: 0
                width: panel.visible ? panel.width : 0
                height: panel.visible ? panel.height : 0
            }

            Timer {
                id: focusTimer
                interval: 70
                repeat: false
                onTriggered: searchInput.forceActiveFocus()
            }

            Connections {
                target: OverviewState
                function onOpenChanged() {
                    if (OverviewState.open) {
                        panel.query = ""
                        panel.tab = "recent"
                        panel.resetDrag()
                        focusTimer.restart()
                    }
                }
            }

            Component.onCompleted: {
                if (OverviewState.open)
                    focusTimer.restart()
            }

            Rectangle {
                anchors.fill: parent
                color: Theme.scrimGlass
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: OverviewState.close()
            }

            Rectangle {
                id: container
                anchors.centerIn: parent
                width: Math.min(1180, parent.width - 100)
                height: Math.min(740, parent.height - 96)
                radius: 26
                color: Theme.glass
                border.width: 1
                border.color: Theme.glassBorderStrong
                clip: true

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.AllButtons
                    onWheel: wheel => wheel.accepted = true
                }

                // ---------- cabecera ----------
                Rectangle {
                    id: brandTile
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.leftMargin: 22
                    anchors.topMargin: 20
                    width: 44
                    height: 44
                    radius: 14
                    color: Theme.mint

                    Text {
                        anchors.centerIn: parent
                        text: "grid_view"
                        font.family: Config.options.appearance.iconFontFamily
                        font.pixelSize: 24
                        color: Theme.mintText
                    }
                }

                Column {
                    id: brandTitle
                    anchors.left: brandTile.right
                    anchors.leftMargin: 12
                    anchors.verticalCenter: brandTile.verticalCenter
                    spacing: 1

                    Row {
                        spacing: 7
                        Text {
                            text: "Kritteria Hub"
                            color: Theme.glassText
                            font.family: Config.options.appearance.fontFamily
                            font.pixelSize: 17
                            font.weight: Font.Bold
                        }
                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 58
                            height: 18
                            radius: 9
                            color: Theme.mintSoft
                            Text {
                                anchors.centerIn: parent
                                text: "v2"
                                color: Theme.mint
                                font.family: Config.options.appearance.fontFamily
                                font.pixelSize: 9
                                font.weight: Font.Bold
                            }
                        }
                    }
                    Text {
                        text: "Aplicaciones y espacios de trabajo · arrastra una app a un espacio"
                        color: Theme.glassTextMuted
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 9
                    }
                }

                Rectangle {
                    id: searchBar
                    anchors.left: brandTitle.right
                    anchors.leftMargin: 22
                    anchors.right: closeButton.left
                    anchors.rightMargin: 12
                    anchors.verticalCenter: brandTile.verticalCenter
                    height: 42
                    radius: 21
                    color: Theme.glassSoft
                    border.width: searchInput.activeFocus ? 1 : 0
                    border.color: Theme.mint

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 14
                        anchors.verticalCenter: parent.verticalCenter
                        text: "search"
                        font.family: Config.options.appearance.iconFontFamily
                        font.pixelSize: 19
                        color: searchInput.activeFocus ? Theme.mint : Theme.glassTextMuted
                    }

                    TextInput {
                        id: searchInput
                        anchors.left: parent.left
                        anchors.leftMargin: 42
                        anchors.right: parent.right
                        anchors.rightMargin: 14
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        verticalAlignment: TextInput.AlignVCenter
                        color: Theme.glassText
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 13
                        selectionColor: Theme.mint
                        selectedTextColor: Theme.mintText
                        clip: true

                        onTextChanged: panel.query = text
                        onAccepted: {
                            if (panel.results.length > 0)
                                panel.launch(panel.results[0])
                        }
                        Keys.onEscapePressed: {
                            if (text.length > 0) {
                                text = ""
                                event.accepted = true
                            } else {
                                OverviewState.close()
                            }
                        }
                    }

                    Text {
                        anchors.left: searchInput.left
                        anchors.verticalCenter: parent.verticalCenter
                        visible: searchInput.text.length === 0
                        text: "Buscar aplicaciones, categorías o comandos…"
                        color: Theme.glassTextMuted
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 12
                    }
                }

                Rectangle {
                    id: closeButton
                    anchors.right: parent.right
                    anchors.rightMargin: 20
                    anchors.verticalCenter: brandTile.verticalCenter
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
                        onClicked: OverviewState.close()
                    }
                }

                // ---------- pestañas ----------
                Row {
                    id: tabsRow
                    anchors.left: parent.left
                    anchors.leftMargin: 22
                    anchors.top: brandTile.bottom
                    anchors.topMargin: 14
                    spacing: 8

                    component TabChip: Rectangle {
                        id: chip
                        required property string tabId
                        required property string label
                        required property int count
                        readonly property bool active: panel.tab === chip.tabId

                        width: chipLabel.implicitWidth + 34
                        height: 32
                        radius: 16
                        color: chip.active ? Theme.mint : (chipArea.containsMouse ? Theme.glassCardHover : Theme.glassCard)
                        border.width: 1
                        border.color: chip.active ? "transparent" : Theme.glassBorder

                        Behavior on color { ColorAnimation { duration: 120 } }

                        Row {
                            id: chipLabel
                            anchors.centerIn: parent
                            spacing: 6
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: chip.label
                                color: chip.active ? Theme.mintText : Theme.glassText
                                font.family: Config.options.appearance.fontFamily
                                font.pixelSize: 11
                                font.weight: Font.DemiBold
                            }
                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                width: cntText.implicitWidth + 10
                                height: 17
                                radius: 9
                                color: chip.active ? Qt.rgba(0, 0, 0, 0.14) : Theme.glassSoft
                                Text {
                                    id: cntText
                                    anchors.centerIn: parent
                                    text: chip.count
                                    color: chip.active ? Theme.mintText : Theme.glassTextSecondary
                                    font.family: Config.options.appearance.fontFamily
                                    font.pixelSize: 8
                                    font.weight: Font.DemiBold
                                }
                            }
                        }

                        MouseArea {
                            id: chipArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: panel.tab = chip.tabId
                        }
                    }

                    TabChip {
                        tabId: "recent"
                        label: "Recientes"
                        count: panel.recentApps.length
                    }
                    TabChip {
                        tabId: "installed"
                        label: "Instaladas"
                        count: panel.allApps.length
                    }
                }

                Row {
                    anchors.left: tabsRow.right
                    anchors.leftMargin: 14
                    anchors.right: parent.right
                    anchors.rightMargin: 22
                    anchors.verticalCenter: tabsRow.verticalCenter
                    spacing: 6
                    visible: parent.width > 860

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 22
                        height: 22
                        radius: 8
                        color: Theme.mintSoft
                        Text {
                            anchors.centerIn: parent
                            text: "open_in_new"
                            font.family: Config.options.appearance.iconFontFamily
                            font.pixelSize: 13
                            color: Theme.mint
                        }
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Clic para abrir · Arrastra a un espacio · Navega con ↑↓"
                        color: Theme.glassTextMuted
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 9
                    }
                }

                // ---------- cuerpo ----------
                Row {
                    id: body
                    anchors.top: tabsRow.bottom
                    anchors.topMargin: 14
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.leftMargin: 22
                    anchors.rightMargin: 22
                    anchors.bottomMargin: 20
                    spacing: 16

                    // Lista / cuadrícula de apps
                    Item {
                        id: appsPane
                        width: body.width - wsPane.width - 16
                        height: body.height

                        GridView {
                            id: appGrid
                            anchors.fill: parent
                            anchors.rightMargin: 4
                            clip: true
                            cellWidth: Math.max(180, Math.floor(width / (width > 760 ? 3 : 2)))
                            cellHeight: 132
                            model: panel.visible ? panel.results : []
                            boundsBehavior: Flickable.StopAtBounds
                            cacheBuffer: 600

                            ScrollBar.vertical: ScrollBar {
                                policy: ScrollBar.AsNeeded
                                contentItem: Rectangle {
                                    implicitWidth: 4
                                    radius: 2
                                    color: Theme.glassBorderStrong
                                }
                            }

                            delegate: Item {
                                id: cell
                                required property var modelData
                                required property int index

                                readonly property real pad: 5
                                readonly property bool isRunning: {
                                    if (!cell.modelData)
                                        return false
                                    const list = ClientsService.clientsForApp(cell.modelData.id || "")
                                    return list.length > 0
                                }

                                width: appGrid.cellWidth
                                height: appGrid.cellHeight

                                Rectangle {
                                    id: card
                                    x: cell.pad
                                    y: cell.pad
                                    width: cell.width - cell.pad * 2
                                    height: cell.height - cell.pad * 2
                                    radius: 18
                                    color: cardHover.hovered || (panel.dragEntry && panel.dragAppId === cell.modelData.id)
                                        ? Theme.glassCardHover
                                        : Theme.glassCard
                                    border.width: 1
                                    border.color: cardHover.hovered ? Theme.mint : Theme.glassBorder

                                    Behavior on color { ColorAnimation { duration: 120 } }
                                    Behavior on border.color { ColorAnimation { duration: 120 } }

                                    HoverHandler { id: cardHover }

                                    // icono
                                    Rectangle {
                                        id: iconTile
                                        anchors.left: parent.left
                                        anchors.top: parent.top
                                        anchors.leftMargin: 12
                                        anchors.topMargin: 12
                                        width: 44
                                        height: 44
                                        radius: 14
                                        color: Theme.glassSoft

                                        Image {
                                            id: appIconImage
                                            anchors.centerIn: parent
                                            width: 28
                                            height: 28
                                            source: Quickshell.iconPath(cell.modelData.icon || "", "application-x-executable")
                                            sourceSize.width: 64
                                            sourceSize.height: 64
                                            fillMode: Image.PreserveAspectFit
                                            smooth: true
                                            asynchronous: true
                                        }
                                        Rectangle {
                                            anchors.centerIn: parent
                                            visible: appIconImage.status === Image.Error
                                            width: 28
                                            height: 28
                                            radius: 9
                                            color: Theme.mintSoft
                                            Text {
                                                anchors.centerIn: parent
                                                text: "apps"
                                                font.family: Config.options.appearance.iconFontFamily
                                                font.pixelSize: 17
                                                color: Theme.mint
                                            }
                                        }
                                    }

                                    // estado de ejecución
                                    Row {
                                        anchors.right: parent.right
                                        anchors.top: parent.top
                                        anchors.rightMargin: 12
                                        anchors.topMargin: 13
                                        spacing: 4
                                        visible: cell.isRunning

                                        Rectangle {
                                            anchors.verticalCenter: parent.verticalCenter
                                            width: 7
                                            height: 7
                                            radius: 4
                                            color: Theme.mint
                                        }
                                        Text {
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: "Abierta"
                                            color: Theme.mint
                                            font.family: Config.options.appearance.fontFamily
                                            font.pixelSize: 8
                                            font.weight: Font.DemiBold
                                        }
                                    }

                                    Column {
                                        anchors.left: iconTile.right
                                        anchors.leftMargin: 10
                                        anchors.right: parent.right
                                        anchors.rightMargin: 12
                                        anchors.top: iconTile.top
                                        spacing: 2

                                        Text {
                                            width: parent.width
                                            text: cell.modelData.name || cell.modelData.id || "Aplicación"
                                            color: Theme.glassText
                                            font.family: Config.options.appearance.fontFamily
                                            font.pixelSize: 12
                                            font.weight: Font.DemiBold
                                            elide: Text.ElideRight
                                        }
                                        Text {
                                            width: parent.width
                                            text: cell.modelData.genericName || cell.modelData.comment || cell.modelData.id || ""
                                            color: Theme.glassTextMuted
                                            font.family: Config.options.appearance.fontFamily
                                            font.pixelSize: 9
                                            elide: Text.ElideRight
                                        }
                                        Text {
                                            width: parent.width
                                            text: cell.modelData.id || ""
                                            color: Qt.rgba(Theme.glassTextMuted.r, Theme.glassTextMuted.g, Theme.glassTextMuted.b, 0.7)
                                            font.family: Config.options.appearance.fontFamily
                                            font.pixelSize: 8
                                            elide: Text.ElideMiddle
                                        }
                                    }

                                    // pie: categoría + botón Abrir
                                    Rectangle {
                                        id: categoryPill
                                        anchors.left: parent.left
                                        anchors.bottom: parent.bottom
                                        anchors.leftMargin: 12
                                        anchors.bottomMargin: 11
                                        width: Math.min(catText.implicitWidth + 16, parent.width - 96)
                                        height: 22
                                        radius: 11
                                        color: Theme.glassSoft
                                        visible: catText.text !== ""

                                        Text {
                                            id: catText
                                            anchors.centerIn: parent
                                            width: parent.width - 14
                                            horizontalAlignment: Text.AlignHCenter
                                            elide: Text.ElideRight
                                            text: {
                                                const e = cell.modelData
                                                const cats = e.categories
                                                if (Array.isArray(cats) && cats.length > 0)
                                                    return String(cats[0])
                                                if (typeof cats === "string" && cats.length > 0)
                                                    return cats.split(";")[0]
                                                return e.genericName || "Aplicación"
                                            }
                                            color: Theme.glassTextSecondary
                                            font.family: Config.options.appearance.fontFamily
                                            font.pixelSize: 8
                                        }
                                    }

                                    Rectangle {
                                        id: openPill
                                        anchors.right: parent.right
                                        anchors.bottom: parent.bottom
                                        anchors.rightMargin: 12
                                        anchors.bottomMargin: 11
                                        width: openText.implicitWidth + 24
                                        height: 24
                                        radius: 12
                                        color: cardHover.hovered ? Theme.mint : Theme.mintSoft

                                        Behavior on color { ColorAnimation { duration: 120 } }

                                        Row {
                                            anchors.centerIn: parent
                                            spacing: 4
                                            Text {
                                                anchors.verticalCenter: parent.verticalCenter
                                                text: "Abrir"
                                                id: openText
                                                color: cardHover.hovered ? Theme.mintText : Theme.mint
                                                font.family: Config.options.appearance.fontFamily
                                                font.pixelSize: 9
                                                font.weight: Font.DemiBold
                                            }
                                        }
                                    }

                                    MouseArea {
                                        id: cardMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        acceptedButtons: Qt.LeftButton
                                        preventStealing: true
                                        cursorShape: pressed && dragStarted ? Qt.ClosedHandCursor : Qt.PointingHandCursor

                                        property real pressX: 0
                                        property real pressY: 0
                                        property bool dragStarted: false

                                        onPressed: mouse => {
                                            const p = cardMouse.mapToItem(container, mouse.x, mouse.y)
                                            pressX = p.x
                                            pressY = p.y
                                            dragStarted = false
                                        }
                                        onPositionChanged: mouse => {
                                            if (!pressed)
                                                return
                                            const p = cardMouse.mapToItem(container, mouse.x, mouse.y)
                                            if (!dragStarted && Math.hypot(p.x - pressX, p.y - pressY) > 9) {
                                                dragStarted = true
                                                panel.dragEntry = cell.modelData
                                                panel.dragAppId = cell.modelData.id || ""
                                            }
                                            if (dragStarted) {
                                                panel.dragX = p.x
                                                panel.dragY = p.y
                                                panel.hoverWorkspace = panel.workspaceAt(p.x, p.y)
                                            }
                                        }
                                        onReleased: {
                                            if (dragStarted) {
                                                const entry = panel.dragEntry
                                                const ws = panel.hoverWorkspace
                                                if (ws > 0 && entry) {
                                                    panel.dropOnWorkspace(ws, entry)
                                                } else {
                                                    panel.resetDrag()
                                                }
                                            } else {
                                                panel.launch(cell.modelData)
                                            }
                                            dragStarted = false
                                        }
                                        onCanceled: {
                                            dragStarted = false
                                            panel.resetDrag()
                                        }
                                    }
                                }
                            }
                        }

                        // estado vacío
                        Column {
                            anchors.centerIn: parent
                            spacing: 8
                            visible: panel.results.length === 0

                            Rectangle {
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: 54
                                height: 54
                                radius: 18
                                color: Theme.glassSoft
                                Text {
                                    anchors.centerIn: parent
                                    text: "search_off"
                                    font.family: Config.options.appearance.iconFontFamily
                                    font.pixelSize: 26
                                    color: Theme.glassTextMuted
                                }
                            }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: panel.query !== "" ? "Sin resultados para \"" + panel.query + "\"" : "Aún no hay apps recientes"
                                color: Theme.glassTextSecondary
                                font.family: Config.options.appearance.fontFamily
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                            }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: panel.tab === "recent" && panel.query === ""
                                    ? "Abre una app o cambia a Instaladas para ver todo"
                                    : "Prueba con otro nombre o categoría"
                                color: Theme.glassTextMuted
                                font.family: Config.options.appearance.fontFamily
                                font.pixelSize: 9
                            }
                        }
                    }

                    // Espacios de trabajo
                    Rectangle {
                        id: wsPane
                        width: 300
                        height: body.height
                        radius: 20
                        color: Theme.glassCard
                        border.width: 1
                        border.color: Theme.glassBorder

                        Column {
                            anchors.fill: parent
                            anchors.margins: 14
                            spacing: 10

                            Row {
                                width: parent.width
                                spacing: 8

                                Rectangle {
                                    width: 28
                                    height: 28
                                    radius: 9
                                    color: Theme.mintSoft
                                    Text {
                                        anchors.centerIn: parent
                                        text: "grid_view"
                                        font.family: Config.options.appearance.iconFontFamily
                                        font.pixelSize: 16
                                        color: Theme.mint
                                    }
                                }
                                Column {
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 0
                                    Text {
                                        text: "Espacios de trabajo"
                                        color: Theme.glassText
                                        font.family: Config.options.appearance.fontFamily
                                        font.pixelSize: 12
                                        font.weight: Font.DemiBold
                                    }
                                    Text {
                                        text: root.workspaceCount + " espacios · suelta apps aquí"
                                        color: Theme.glassTextMuted
                                        font.family: Config.options.appearance.fontFamily
                                        font.pixelSize: 8
                                    }
                                }
                            }

                            Grid {
                                id: wsGrid
                                width: parent.width
                                columns: 2
                                spacing: 10

                                Repeater {
                                    model: root.workspaceIds

                                    delegate: Rectangle {
                                        id: wsCard
                                        required property int modelData

                                        readonly property bool wsActive: root.isActiveWorkspace(wsCard.modelData)
                                        readonly property int wsCount: root.workspaceClientCount(wsCard.modelData)
                                        readonly property bool isTarget: panel.hoverWorkspace === wsCard.modelData

                                        width: (wsGrid.width - 10) / 2
                                        height: 116
                                        radius: 15
                                        color: wsCard.isTarget
                                            ? Qt.rgba(Theme.mint.r, Theme.mint.g, Theme.mint.b, 0.22)
                                            : (wsCard.wsActive ? Qt.rgba(Theme.mint.r, Theme.mint.g, Theme.mint.b, 0.10)
                                                : (wsArea.containsMouse ? Theme.glassCardHover : Theme.glassSoft))
                                        border.width: wsCard.isTarget || wsCard.wsActive ? 1 : 1
                                        border.color: wsCard.isTarget ? Theme.mint : (wsCard.wsActive ? Qt.rgba(Theme.mint.r, Theme.mint.g, Theme.mint.b, 0.5) : Theme.glassBorder)

                                        Behavior on color { ColorAnimation { duration: 110 } }
                                        Behavior on border.color { ColorAnimation { duration: 110 } }

                                        Column {
                                            anchors.fill: parent
                                            anchors.margins: 10
                                            spacing: 5

                                            Row {
                                                width: parent.width
                                                spacing: 6

                                                Rectangle {
                                                    width: 25
                                                    height: 25
                                                    radius: 9
                                                    color: wsCard.wsActive || wsCard.isTarget ? Theme.mint : Theme.glassCard
                                                    Text {
                                                        anchors.centerIn: parent
                                                        text: wsCard.modelData
                                                        color: wsCard.wsActive || wsCard.isTarget ? Theme.mintText : Theme.glassTextSecondary
                                                        font.family: Config.options.appearance.fontFamily
                                                        font.pixelSize: 12
                                                        font.weight: Font.Bold
                                                    }
                                                }
                                                Text {
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    width: parent.width - 25 - (activeBadge.visible ? activeBadge.width + 12 : 6)
                                                    text: "Espacio " + wsCard.modelData
                                                    color: Theme.glassText
                                                    font.family: Config.options.appearance.fontFamily
                                                    font.pixelSize: 10
                                                    font.weight: Font.DemiBold
                                                    elide: Text.ElideRight
                                                }
                                                Rectangle {
                                                    id: activeBadge
                                                    visible: wsCard.wsActive
                                                    width: 38
                                                    height: 16
                                                    radius: 8
                                                    color: Theme.mint
                                                    Text {
                                                        anchors.centerIn: parent
                                                        text: "Activo"
                                                        color: Theme.mintText
                                                        font.family: Config.options.appearance.fontFamily
                                                        font.pixelSize: 7
                                                        font.weight: Font.Bold
                                                    }
                                                }
                                            }

                                            Row {
                                                width: parent.width
                                                spacing: 4
                                                Text {
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    text: "web_asset"
                                                    font.family: Config.options.appearance.iconFontFamily
                                                    font.pixelSize: 12
                                                    color: Theme.mint
                                                }
                                                Text {
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    width: parent.width - 16
                                                    text: wsCard.wsCount + (wsCard.wsCount === 1 ? " ventana" : " ventanas")
                                                    color: Theme.glassTextSecondary
                                                    font.family: Config.options.appearance.fontFamily
                                                    font.pixelSize: 9
                                                    elide: Text.ElideRight
                                                }
                                            }

                                            Text {
                                                width: parent.width
                                                height: 26
                                                text: wsCard.isTarget
                                                    ? "Suelta para colocar aquí"
                                                    : (root.workspaceTitles(wsCard.modelData) || (wsCard.wsCount === 0 ? "Sin ventanas abiertas" : ""))
                                                color: wsCard.isTarget ? Theme.mint : Theme.glassTextMuted
                                                font.family: Config.options.appearance.fontFamily
                                                font.pixelSize: 8
                                                font.weight: wsCard.isTarget ? Font.DemiBold : Font.Normal
                                                wrapMode: Text.WordWrap
                                                maximumLineCount: 2
                                                elide: Text.ElideRight
                                            }
                                        }

                                        MouseArea {
                                            id: wsArea
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            enabled: panel.dragEntry === null
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: root.switchToWorkspace(wsCard.modelData)
                                        }
                                    }
                                }
                            }

                            Item { width: 1; height: 1 }

                            Rectangle {
                                width: parent.width
                                height: 54
                                radius: 14
                                color: Theme.glassSoft

                                Row {
                                    anchors.fill: parent
                                    anchors.margins: 10
                                    spacing: 8
                                    Rectangle {
                                        width: 30
                                        height: 30
                                        radius: 10
                                        color: Theme.mintSoft
                                        Text {
                                            anchors.centerIn: parent
                                            text: "drag_indicator"
                                            font.family: Config.options.appearance.iconFontFamily
                                            font.pixelSize: 17
                                            color: Theme.mint
                                        }
                                    }
                                    Column {
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: parent.width - 38
                                        spacing: 1
                                        Text {
                                            text: "Arrastra y suelta"
                                            color: Theme.glassText
                                            font.family: Config.options.appearance.fontFamily
                                            font.pixelSize: 10
                                            font.weight: Font.DemiBold
                                        }
                                        Text {
                                            width: parent.width
                                            text: "Si la app ya está abierta, su ventana se mueve al espacio; si no, se abre allí."
                                            color: Theme.glassTextMuted
                                            font.family: Config.options.appearance.fontFamily
                                            font.pixelSize: 8
                                            wrapMode: Text.WordWrap
                                            maximumLineCount: 2
                                            elide: Text.ElideRight
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // ---------- chip flotante durante el arrastre ----------
                Rectangle {
                    id: dragGhost
                    visible: panel.dragEntry !== null
                    x: Math.max(8, Math.min(container.width - width - 8, panel.dragX - width / 2))
                    y: Math.max(8, Math.min(container.height - height - 8, panel.dragY - height - 14))
                    width: ghostRow.implicitWidth + 22
                    height: 38
                    radius: 19
                    color: Theme.mint
                    border.width: 1
                    border.color: Qt.rgba(1, 1, 1, 0.3)
                    z: 500
                    opacity: 0.96

                    Row {
                        id: ghostRow
                        anchors.centerIn: parent
                        spacing: 7

                        Image {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 22
                            height: 22
                            source: panel.dragEntry
                                ? Quickshell.iconPath(panel.dragEntry.icon || "", "application-x-executable")
                                : ""
                            sourceSize.width: 48
                            sourceSize.height: 48
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: panel.dragEntry ? (panel.dragEntry.name || panel.dragEntry.id || "App") : ""
                            color: Theme.mintText
                            font.family: Config.options.appearance.fontFamily
                            font.pixelSize: 11
                            font.weight: Font.Bold
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: panel.hoverWorkspace > 0 ? "→ Espacio " + panel.hoverWorkspace : "→"
                            color: Qt.rgba(Theme.mintText.r, Theme.mintText.g, Theme.mintText.b, 0.75)
                            font.family: Config.options.appearance.fontFamily
                            font.pixelSize: 10
                            font.weight: Font.DemiBold
                        }
                    }
                }
            }
        }
    }
}
