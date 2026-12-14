pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.config
import qs.services

Scope {
    id: root

    readonly property int workspaceCount: Math.max(1, Config.options.bar.workspaceCount || 5)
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

    function workspaceCountFor(id) {
        const w = root.workspaceObj(id)
        return (w && w.toplevels) ? w.toplevels.values.length : 0
    }

    function workspaceTitles(id) {
        const w = root.workspaceObj(id)
        if (!w || !w.toplevels)
            return ""
        return w.toplevels.values
            .map(t => t.title || "")
            .filter(s => s.length > 0)
            .slice(0, 2)
            .join(" · ")
    }

    function switchToWorkspace(id) {
        Hyprland.dispatch("hl.dsp.focus({ workspace = " + id + " })")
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
            property int selectedIndex: 0

            readonly property var allApps: {
                const list = Array.from(DesktopEntries.applications.values)
                    .filter(e => e && !e.noDisplay && ((e.name || "").length > 0 || (e.id || "").length > 0))
                list.sort((a, b) => (a.name || a.id || "").localeCompare(b.name || b.id || ""))
                return list
            }

            readonly property var results: {
                const q = panel.query.trim().toLowerCase()
                if (q === "")
                    return panel.allApps
                return panel.allApps.filter(e => {
                    const hay = [e.name, e.genericName, e.comment, e.id, e.keywords]
                        .map(x => (x || "")).join(" ").toLowerCase()
                    return hay.indexOf(q) !== -1
                })
            }

            function setQuery(text) {
                panel.query = text
                panel.selectedIndex = 0
            }

            function moveSelection(delta) {
                const n = panel.results.length
                if (n === 0)
                    return
                panel.selectedIndex = (panel.selectedIndex + delta + n) % n
                appList.positionViewAtIndex(panel.selectedIndex, ListView.Contain)
            }

            function launch(entry) {
                if (!entry)
                    return
                try {
                    entry.execute()
                } catch (err) {
                    console.warn("overview: no se pudo lanzar", err)
                }
                OverviewState.close()
            }

            function activateSelected() {
                if (panel.results.length === 0)
                    return
                panel.launch(panel.results[Math.min(panel.selectedIndex, panel.results.length - 1)])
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

            onResultsChanged: {
                if (panel.selectedIndex >= panel.results.length)
                    panel.selectedIndex = Math.max(0, panel.results.length - 1)
            }

            Timer {
                id: focusTimer
                interval: 60
                repeat: false
                onTriggered: searchInput.forceActiveFocus()
            }

            Connections {
                target: OverviewState
                function onOpenChanged() {
                    if (OverviewState.open) {
                        searchInput.text = ""
                        panel.selectedIndex = 0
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
                color: Qt.rgba(0, 0, 0, 0.55)
            }

            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    GradientStop {
                        position: 0.0
                        color: Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.10)
                    }
                    GradientStop {
                        position: 0.5
                        color: "transparent"
                    }
                    GradientStop {
                        position: 1.0
                        color: Qt.rgba(Theme.surfaceContainerLowest.r, Theme.surfaceContainerLowest.g,
                            Theme.surfaceContainerLowest.b, 0.65)
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: OverviewState.close()
            }

            Rectangle {
                id: container
                anchors.centerIn: parent
                width: Math.min(1080, parent.width - 120)
                height: Math.min(660, parent.height - 140)
                radius: 26
                color: Theme.islandBackground
                border.width: 1
                border.color: Theme.islandBorder
                clip: true

                Rectangle {
                    id: searchBar
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: 22
                    height: 56
                    radius: 16
                    color: Theme.surfaceContainerLow
                    border.width: 1
                    border.color: searchInput.activeFocus ? Theme.accent : Theme.islandBorder

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 16
                        anchors.verticalCenter: parent.verticalCenter
                        text: "search"
                        font.family: Config.options.appearance.iconFontFamily
                        font.pixelSize: 22
                        color: Theme.textMuted
                    }

                    TextInput {
                        id: searchInput
                        anchors.left: parent.left
                        anchors.leftMargin: 50
                        anchors.right: parent.right
                        anchors.rightMargin: 16
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        verticalAlignment: TextInput.AlignVCenter
                        color: Theme.textPrimary
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 16
                        selectionColor: Theme.accent
                        selectedTextColor: Theme.accentText

                        onTextChanged: panel.setQuery(text)
                        onAccepted: panel.activateSelected()

                        Keys.onUpPressed: event => {
                            panel.moveSelection(-1)
                            event.accepted = true
                        }
                        Keys.onDownPressed: event => {
                            panel.moveSelection(1)
                            event.accepted = true
                        }
                        Keys.onEscapePressed: event => {
                            OverviewState.close()
                            event.accepted = true
                        }
                    }

                    Text {
                        anchors.left: searchInput.left
                        anchors.verticalCenter: parent.verticalCenter
                        visible: searchInput.text.length === 0
                        text: "Buscar aplicaciones…"
                        color: Theme.textMuted
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 16
                    }
                }

                Row {
                    id: body
                    anchors.top: searchBar.bottom
                    anchors.topMargin: 16
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: footer.top
                    anchors.bottomMargin: 10
                    anchors.leftMargin: 22
                    anchors.rightMargin: 22
                    spacing: 18

                    Item {
                        id: appsPane
                        width: (body.width - 18) * 0.62
                        height: body.height

                        ListView {
                            id: appList
                            anchors.fill: parent
                            clip: true
                            spacing: 3
                            model: panel.visible ? panel.results : []

                            delegate: Rectangle {
                                id: appRow
                                required property var modelData
                                required property int index

                                width: appList.width
                                height: 54
                                radius: 12
                                color: appRow.index === panel.selectedIndex ? Theme.hoverBackground : "transparent"

                                Image {
                                    id: appIcon
                                    width: 32
                                    height: 32
                                    anchors.left: parent.left
                                    anchors.leftMargin: 12
                                    anchors.verticalCenter: parent.verticalCenter
                                    source: Quickshell.iconPath(appRow.modelData.icon || "", "application-x-executable")
                                    fillMode: Image.PreserveAspectFit
                                    smooth: true
                                }

                                Column {
                                    anchors.left: appIcon.right
                                    anchors.leftMargin: 12
                                    anchors.right: parent.right
                                    anchors.rightMargin: 12
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 1

                                    Text {
                                        width: parent.width
                                        text: appRow.modelData.name || appRow.modelData.id || ""
                                        color: appRow.index === panel.selectedIndex ? Theme.textPrimary : Theme.textSecondary
                                        font.family: Config.options.appearance.fontFamily
                                        font.pixelSize: 13
                                        elide: Text.ElideRight
                                    }
                                    Text {
                                        width: parent.width
                                        text: appRow.modelData.id || ""
                                        color: Theme.textMuted
                                        font.family: Config.options.appearance.fontFamily
                                        font.pixelSize: 10
                                        elide: Text.ElideRight
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        panel.selectedIndex = appRow.index
                                        panel.launch(appRow.modelData)
                                    }
                                }
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: panel.results.length === 0
                            text: "Sin resultados"
                            color: Theme.textMuted
                            font.family: Config.options.appearance.fontFamily
                            font.pixelSize: 14
                        }
                    }

                    Rectangle {
                        id: wsPane
                        width: body.width - appsPane.width - 18
                        height: body.height
                        radius: 16
                        color: Theme.surfaceContainerLow
                        border.width: 1
                        border.color: Theme.islandBorder

                        Column {
                            anchors.fill: parent
                            anchors.margins: 14
                            spacing: 10

                            Text {
                                width: parent.width
                                text: "Espacios de trabajo"
                                color: Theme.textSecondary
                                font.family: Config.options.appearance.fontFamily
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                            }

                            ListView {
                                id: wsList
                                width: parent.width
                                height: parent.height - 26
                                clip: true
                                spacing: 8
                                model: root.workspaceIds

                                delegate: Rectangle {
                                    id: wsRow
                                    required property int modelData

                                    readonly property bool wsActive: root.isActiveWorkspace(wsRow.modelData)
                                    readonly property int wsCount: root.workspaceCountFor(wsRow.modelData)

                                    width: wsList.width
                                    height: 56
                                    radius: 12
                                    color: wsRow.wsActive ? Theme.primaryContainer : Theme.surfaceContainerHigh
                                    border.width: wsRow.wsActive ? 1 : 0
                                    border.color: Theme.accent

                                    Text {
                                        id: wsNumber
                                        anchors.left: parent.left
                                        anchors.leftMargin: 14
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: 26
                                        text: wsRow.modelData
                                        color: wsRow.wsActive ? Theme.primaryContainerText : Theme.textPrimary
                                        font.family: Config.options.appearance.fontFamily
                                        font.pixelSize: 18
                                        font.weight: Font.Bold
                                    }

                                    Column {
                                        anchors.left: wsNumber.right
                                        anchors.leftMargin: 8
                                        anchors.right: parent.right
                                        anchors.rightMargin: 14
                                        anchors.verticalCenter: parent.verticalCenter
                                        spacing: 2

                                        Text {
                                            width: parent.width
                                            text: wsRow.wsCount
                                                + (wsRow.wsCount === 1 ? " ventana" : " ventanas")
                                            color: wsRow.wsActive ? Theme.primaryContainerText : Theme.textSecondary
                                            font.family: Config.options.appearance.fontFamily
                                            font.pixelSize: 11
                                        }
                                        Text {
                                            width: parent.width
                                            text: root.workspaceTitles(wsRow.modelData) || "vacío"
                                            color: wsRow.wsActive ? Theme.primaryContainerText : Theme.textMuted
                                            font.family: Config.options.appearance.fontFamily
                                            font.pixelSize: 10
                                            elide: Text.ElideRight
                                        }
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.switchToWorkspace(wsRow.modelData)
                                    }
                                }
                            }
                        }
                    }
                }

                Text {
                    id: footer
                    anchors.left: parent.left
                    anchors.bottom: parent.bottom
                    anchors.margins: 22
                    text: "↑↓ navegar   ·   Enter abrir   ·   Esc cerrar"
                    color: Theme.textMuted
                    font.family: Config.options.appearance.fontFamily
                    font.pixelSize: 11
                }
            }
        }
    }
}
