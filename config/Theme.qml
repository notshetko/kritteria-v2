pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string defaultThemePath: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state"))
        + "/quickshell/user/generated/colors.json"
    readonly property string activePath: (Config.options.appearance.themeFile ?? "") !== ""
        ? Config.options.appearance.themeFile
        : defaultThemePath

    property bool darkMode: background.hslLightness < 0.5

    // Tokens Material 3 (alimentados por skwd-wall-v2 / matugen, con fallback oscuro).
    // Ojo: propiedades que empiezan con "on" están reservadas para señales en QML,
    // por eso usamos sufijo "Text" para los roles *on-*.
    property color background: "#111318"
    property color bgText: "#e1e2e9"
    property color surface: "#111318"
    property color surfaceDim: "#111318"
    property color surfaceBright: "#37393e"
    property color surfaceContainerLowest: "#0c0e13"
    property color surfaceContainerLow: "#191c20"
    property color surfaceContainer: "#1d2024"
    property color surfaceContainerHigh: "#282a2f"
    property color surfaceContainerHighest: "#32353a"
    property color surfaceText: "#e1e2e9"
    property color surfaceVariantText: "#c3c6cf"
    property color primary: "#cba6f7"
    property color primaryText: "#1e1e2e"
    property color primaryContainer: "#2d2a3e"
    property color primaryContainerText: "#e9ddff"
    property color secondary: "#bcc7dc"
    property color secondaryText: "#263141"
    property color secondaryContainer: "#3d4758"
    property color secondaryContainerText: "#d8e3f8"
    property color tertiary: "#dabde2"
    property color tertiaryText: "#3d2946"
    property color tertiaryContainer: "#553f5e"
    property color tertiaryContainerText: "#f6d9ff"
    property color outline: "#8d9199"
    property color outlineVariant: "#43474e"
    property color error: "#f38ba8"
    property color errorText: "#690005"
    property color errorContainer: "#492732"
    property color errorContainerText: "#ffdad6"

    // Escala M3 Expressive: radios, espaciado y tipografía.
    readonly property int radiusXs: 8
    readonly property int radiusSm: 12
    readonly property int radiusMd: 16
    readonly property int radiusLg: 22
    readonly property int radiusXl: 28
    readonly property int radiusFull: 999

    readonly property int space1: 4
    readonly property int space2: 8
    readonly property int space3: 12
    readonly property int space4: 16
    readonly property int space5: 20
    readonly property int space6: 24

    readonly property int fontLabel: 10
    readonly property int fontBody: 12
    readonly property int fontTitle: 14
    readonly property int fontHeadline: 20
    readonly property int fontDisplay: 76

    // Roles semánticos de la shell
    readonly property color barBackground: Qt.rgba(surfaceContainerLowest.r, surfaceContainerLowest.g, surfaceContainerLowest.b, Config.options.appearance.barOpacity)
    readonly property color barBorder: Qt.rgba(outlineVariant.r, outlineVariant.g, outlineVariant.b, 0.10)
    readonly property color pillBackground: Qt.rgba(surfaceContainerLow.r, surfaceContainerLow.g, surfaceContainerLow.b, Config.options.appearance.pillOpacity)
    readonly property color pillBorder: Qt.rgba(outlineVariant.r, outlineVariant.g, outlineVariant.b, 0.10)
    readonly property color islandBackground: Qt.rgba(surfaceContainerLow.r, surfaceContainerLow.g, surfaceContainerLow.b, 0.92)
    readonly property color islandHoverBackground: Qt.rgba(surfaceContainer.r, surfaceContainer.g, surfaceContainer.b, 0.94)
    readonly property color islandExpandedBackground: Qt.rgba(surfaceContainerLow.r, surfaceContainerLow.g, surfaceContainerLow.b, 0.97)
    readonly property color islandBorder: Qt.rgba(outlineVariant.r, outlineVariant.g, outlineVariant.b, 0.16)
    readonly property color hoverBackground: Qt.rgba(surfaceContainerHigh.r, surfaceContainerHigh.g, surfaceContainerHigh.b, 0.88)
    readonly property color controlBackground: Qt.rgba(surfaceContainerHigh.r, surfaceContainerHigh.g, surfaceContainerHigh.b, 0.48)
    readonly property color cardBackground: Qt.rgba(surfaceContainerLow.r, surfaceContainerLow.g, surfaceContainerLow.b, 0.84)
    readonly property color cardBorder: Qt.rgba(outlineVariant.r, outlineVariant.g, outlineVariant.b, 0.12)
    readonly property color accentSoft: Qt.rgba(primary.r, primary.g, primary.b, 0.14)
    readonly property color scrim: Qt.rgba(0, 0, 0, 0.55)
    readonly property color separator: Qt.rgba(outlineVariant.r, outlineVariant.g, outlineVariant.b, 0.16)
    readonly property color textPrimary: surfaceText
    readonly property color textSecondary: surfaceVariantText
    readonly property color textMuted: Qt.rgba(surfaceVariantText.r, surfaceVariantText.g, surfaceVariantText.b, 0.55)
    readonly property color accent: primary
    readonly property color accentText: primaryText
    readonly property color danger: error
    readonly property color dangerContainer: errorContainer

    // Kritteria v2 — estilo glass navy + menta del mockup.
    // Se usa en barra, isla, dock, overview, tray y panel de ajustes;
    // el tema dinámico de skwd-wall-v2 sigue alimentando el resto (Lyrica, etc.).
    readonly property color glass: Qt.rgba(0.055, 0.070, 0.145, 0.94)
    readonly property color glassSoft: Qt.rgba(0.085, 0.105, 0.20, 0.86)
    readonly property color glassCard: Qt.rgba(0.125, 0.150, 0.265, 0.74)
    readonly property color glassCardHover: Qt.rgba(0.17, 0.205, 0.35, 0.92)
    readonly property color glassBorder: Qt.rgba(0.72, 0.80, 1.0, 0.12)
    readonly property color glassBorderStrong: Qt.rgba(0.72, 0.80, 1.0, 0.22)
    readonly property string profileName: Config.options.appearance.profile || "Kritteria"
    readonly property color mint: {
        switch (root.profileName) {
            case "Ámbar": return "#ffc66d"
            case "Lavanda": return "#b9a5ff"
            case "Océano": return "#6fc8ff"
            case "Rosa": return "#ff9bc2"
            default: return "#66e3cf"
        }
    }
    readonly property color mintStrong: Qt.darker(root.mint, 1.12)
    readonly property color mintSoft: Qt.rgba(root.mint.r, root.mint.g, root.mint.b, 0.15)
    readonly property color mintText: "#062a29"
    readonly property color glassText: "#eef2ff"
    readonly property color glassTextSecondary: "#aab6d6"
    readonly property color glassTextMuted: "#7c88ab"
    readonly property color dangerGlass: "#ff8fa3"
    readonly property color scrimGlass: Qt.rgba(0.02, 0.03, 0.08, 0.58)
    readonly property color shadeGlass: Qt.rgba(0.02, 0.03, 0.06, 0.30)

    function applyJson(raw) {
        if (!raw || raw.trim() === "") return
        try {
            const json = JSON.parse(raw)
            const map = {
                background: "background",
                on_background: "bgText",
                backgroundText: "bgText",
                surface: "surface",
                surface_dim: "surfaceDim",
                surface_bright: "surfaceBright",
                surface_container_lowest: "surfaceContainerLowest",
                surface_container_low: "surfaceContainerLow",
                surface_container: "surfaceContainer",
                surfaceContainer: "surfaceContainer",
                surface_container_high: "surfaceContainerHigh",
                surface_container_highest: "surfaceContainerHighest",
                on_surface: "surfaceText",
                surfaceText: "surfaceText",
                on_surface_variant: "surfaceVariantText",
                surfaceVariantText: "surfaceVariantText",
                primary: "primary",
                on_primary: "primaryText",
                primaryText: "primaryText",
                primary_container: "primaryContainer",
                primaryContainer: "primaryContainer",
                on_primary_container: "primaryContainerText",
                primaryContainerText: "primaryContainerText",
                secondary: "secondary",
                on_secondary: "secondaryText",
                secondaryText: "secondaryText",
                secondary_container: "secondaryContainer",
                secondaryContainer: "secondaryContainer",
                on_secondary_container: "secondaryContainerText",
                secondaryContainerText: "secondaryContainerText",
                tertiary: "tertiary",
                on_tertiary: "tertiaryText",
                tertiaryText: "tertiaryText",
                tertiary_container: "tertiaryContainer",
                tertiaryContainer: "tertiaryContainer",
                on_tertiary_container: "tertiaryContainerText",
                tertiaryContainerText: "tertiaryContainerText",
                outline: "outline",
                outline_variant: "outlineVariant",
                error: "error",
                on_error: "errorText",
                errorText: "errorText",
                error_container: "errorContainer",
                errorContainer: "errorContainer",
                on_error_container: "errorContainerText",
                errorContainerText: "errorContainerText"
            }
            for (const srcKey in map) {
                if (json[srcKey]) {
                    root[map[srcKey]] = json[srcKey]
                }
            }
        } catch (e) {
            console.warn("Theme: no se pudo parsear", root.activePath, e)
        }
    }

    Timer {
        id: reloadDelay
        interval: 80
        repeat: false
        onTriggered: root.applyJson(themeFile.text())
    }

    FileView {
        id: themeFile
        path: root.activePath
        watchChanges: true
        onFileChanged: {
            reload()
            reloadDelay.restart()
        }
        onLoaded: root.applyJson(themeFile.text())
    }
}
