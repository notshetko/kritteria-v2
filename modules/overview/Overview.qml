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
        Hyprland.dispatch(Hyprland.usingLua
            ? `hl.dsp.focus({ workspace = ${id} })`
            : `workspace ${id}`)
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
                color: Theme.scrim
            }

            MouseArea {
                anchors.fill: parent
                onClicked: OverviewState.close()
            }

            Rectangle {
                id: container
                anchors.centerIn: parent
                width: Math.min(1040, parent.width - 120)
                height: Math.min(640, parent.height - 140)
                radius: Theme.radiusXl
                color: Theme.islandExpandedBackground
                border.width: 1
                border.color: Theme.islandBorder
                clip: true

                Rectangle {
                    id: searchBar
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: 20
                    height: 52
                    radius: 26
                    color: Theme.controlBackground
                    border.width: searchInput.activeFocus ? 1 : 0
                    border.color: Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.55)

                    Behavior on border.width { NumberAnimation { duration: 120 } }

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 18
                        anchors.verticalCenter: parent.verticalCenter
                        text: "search"
                        font.family: Config.options.appearance.iconFontFamily
                        font.pixelSize: 20
                        color: Theme.textMuted
                    }

                    TextInput {
                        id: searchInput
                        anchors.left: parent.left
                        anchors.leftMargin: 52
                        anchors.right: parent.right
                        anchors.rightMargin: 18
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        verticalAlignment: TextInput.AlignVCenter
                        color: Theme.textPrimary
                        font.family: Config.options.appearance.fontFamily
                        font.pixelSize: 15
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
                        font.pixelSize: 15
                    }
                }

                Row {
                    id: body
                    anchors.top: searchBar.bottom
                    anchors.topMargin: 14
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: footer.top
                    anchors.bottomMargin: 12
                    anchors.leftMargin: 20
                    anchors.rightMargin: 20
                    spacing: 16

                    Item {
                        id: appsPane
                        width: (body.width - 16) * 0.62
                        height: body.height

                        ListView {
                            id: appList
                            anchors.fill: parent
                            clip: true
                            spacing: 2
                            model: panel.visible ? panel.results : []

                            delegate: Rectangle {
                                id: appRow
                                required property var modelData
                                required property int index

                                width: appList.width
                                height: 50
                                radius: Theme.radiusSm
                                color: appRow.index === panel.selectedIndex ? Theme.accentSoft : "transparent"

                                Behavior on color { ColorAnimation { duration: 100 } }

                                Image {
                                    id: appIcon
                                    width: 28
                                    height: 28
                                    anchors.left: parent.left
                                    anchors.leftMargin: 10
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
                                        font.pixelSize: 12
                                        font.weight: appRow.index === panel.selectedIndex ? Font.DemiBold : Font.Normal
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
                            font.pixelSize: 13
                        }
                    }

                    Rectangle {
                        id: wsPane
                        width: body.width - appsPane.width - 16
                        height: body.height
                        radius: Theme.radiusLg
                        color: Theme.controlBackground

                        Column {
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 12

                            Row {
                                width: parent.width
                                spacing: 6

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: "workspaces"
                                    font.family: Config.options.appearance.iconFontFamily
                                    font.pixelSize: 14
                                    color: Theme.textSecondary
                                }
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: "Espacios de trabajo"
                                    color: Theme.textSecondary
                                    font.family: Config.options.appearance.fontFamily
                                    font.pixelSize: 11
                                    font.weight: Font.DemiBold
                                }
                            }

                            ListView {
                                id: wsList
                                width: parent.width
                                height: parent.height - 28
                                clip: true
                                spacing: 8
                                model: root.workspaceIds

                                delegate: Rectangle {
                                    id: wsRow
                                    required property int modelData

                                    readonly property bool wsActive: root.isActiveWorkspace(wsRow.modelData)
                                    readonly property int wsCount: root.workspaceCountFor(wsRow.modelData)

                                    width: wsList.width
                                    height: 54
                                    radius: Theme.radiusSm
                                    color: wsRow.wsActive
                                        ? Theme.accentSoft
                                        : Qt.rgba(Theme.surfaceContainerHigh.r, Theme.surfaceContainerHigh.g, Theme.surfaceContainerHigh.b, 0.35)

                                    Behavior on color { ColorAnimation { duration: 120 } }

                                    Text {
                                        id: wsNumber
                                        anchors.left: parent.left
                                        anchors.leftMargin: 14
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: 24
                                        text: wsRow.modelData
                                        color: wsRow.wsActive ? Theme.accent : Theme.textSecondary
                                        font.family: Config.options.appearance.fontFamily
                                        font.pixelSize: 16
                                        font.weight: Font.DemiBold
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
                                            color: wsRow.wsActive ? Theme.textPrimary : Theme.textSecondary
                                            font.family: Config.options.appearance.fontFamily
                                            font.pixelSize: 11
                                        }
                                        Text {
                                            width: parent.width
                                            text: root.workspaceTitles(wsRow.modelData) || "vacío"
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
                                        onClicked: root.switchToWorkspace(wsRow.modelData)
                                    }
                                }
                            }
                        }
                    }
                }

                Row {
                    id: footer
                    anchors.left: parent.left
                    anchors.bottom: parent.bottom
                    anchors.margins: 20
                    spacing: 14

                    component KeyCap: Rectangle {
                        required property string label
                        implicitWidth: keyCapText.implicitWidth + 12
                        height: 20
                        radius: 6
                        color: Theme.controlBackground

                        Text {
                            id: keyCapText
                            anchors.centerIn: parent
                            text: parent.label
                            color: Theme.textSecondary
                            font.family: Config.options.appearance.fontFamily
                            font.pixelSize: 10
                        }
                    }

                    component Hint: Row {
                        required property string keys
                        required property string action
                        spacing: 6

                        KeyCap { label: parent.keys }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: parent.action
                            color: Theme.textMuted
                            font.family: Config.options.appearance.fontFamily
                            font.pixelSize: 10
                        }
                    }

                    Hint { keys: "↑↓"; action: "navegar" }
                    Hint { keys: "Enter"; action: "abrir" }
                    Hint { keys: "Esc"; action: "cerrar" }
                }
            }
        }
    }
}
