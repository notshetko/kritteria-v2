import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import QtQuick
import qs.config
import qs.services
import qs.modules.bar
import qs.modules.desktop
import qs.modules.lock
import qs.modules.overview
import qs.modules.lyrics
import qs.modules.screenshot

ShellRoot {
    id: root

    // KRITTERIA_TEST vacío => shell normal.
    //   "1" / "widgets" => ventana de prueba de widgets.
    //   "lock"          => preview del lockscreen (ventana flotante, sin bloquear).
    //   "overview"      => preview del overview/launcher abierto al iniciar.
    //   "lyrics"        => preview del widget de letras (demo sincronizada).
    //   "wallpaper"     => preview de los controles de wallpaper (skwd-wall-v2).
    //   "region"        => selector de región abierto al iniciar.
    //   "island"        => preview del island abierto en la página de música.
    readonly property string testMode: Quickshell.env("KRITTERIA_TEST") ?? ""

    // Fuerza la carga del singleton de tema (colores de skwd-wall-v2 en vivo).
    Item {
        visible: false
        readonly property color loadedAccent: Theme.accent
    }

    Component.onCompleted: {
        if (root.testMode === "overview")
            OverviewState.show()
        else if (root.testMode === "region")
            ScreenshotService.start()
    }

    Loader {
        active: root.testMode === ""
        sourceComponent: BarShell {}
    }

    Loader {
        active: root.testMode === "1" || root.testMode === "widgets"
        sourceComponent: WidgetTestWindow {}
    }

    Loader {
        active: root.testMode === "lock"
        sourceComponent: LockPreviewWindow {}
    }

    Loader {
        active: root.testMode === "overview"
        sourceComponent: Overview {}
    }

    Loader {
        active: root.testMode === "lyrics"
        sourceComponent: LyricsPreviewWindow {}
    }

    Loader {
        active: root.testMode === "wallpaper"
        sourceComponent: WallpaperPreviewWindow {}
    }

    Loader {
        active: root.testMode === "region"
        sourceComponent: RegionSelectorOverlay {}
    }

    Loader {
        active: root.testMode === "island"
        sourceComponent: IslandPreviewWindow {}
    }

    // Atajos globales (Hyprland global shortcuts). También se puede enlazar el IPC:
    //   hl.bind(mainMod .. " + Space", hl.dsp.exec_cmd("quickshell ipc -c kritteria-v2 call kritteria toggleOverview"))
    GlobalShortcut {
        name: "kritteria-overview"
        description: "Kritteria: overview + launcher"
        onPressed: OverviewState.toggle()
    }

    GlobalShortcut {
        name: "kritteria-lock"
        description: "Kritteria: bloquear pantalla"
        onPressed: LockState.lock()
    }

    GlobalShortcut {
        name: "kritteria-region"
        description: "Kritteria: captura por región"
        onPressed: ScreenshotService.start()
    }

    GlobalShortcut {
        name: "kritteria-widgets"
        description: "Kritteria: editar widgets de escritorio"
        onPressed: DesktopWidgets.toggleLock()
    }

    IpcHandler {
        target: "kritteria"

        function toggleWidgetsLock(): void {
            DesktopWidgets.toggleLock()
        }

        function widgetsLocked(): bool {
            return DesktopWidgets.locked
        }

        function lock(): void {
            LockState.lock()
        }

        function isLocked(): bool {
            return LockState.locked
        }

        function toggleOverview(): void {
            OverviewState.toggle()
        }

        function openOverview(): void {
            OverviewState.show()
        }

        function closeOverview(): void {
            OverviewState.close()
        }

        function overviewOpen(): bool {
            return OverviewState.open
        }

        function toggleSettings(): void {
            UiState.toggleSettings()
        }

        function openSettings(tab: string): void {
            UiState.openSettings(tab)
        }

        function closeSettings(): void {
            UiState.closeSettings()
        }

        function toggleTray(): void {
            UiState.toggleTray()
        }

        function openTray(): void {
            UiState.openTray()
        }

        function closeTray(): void {
            UiState.closeTray()
        }

        function toast(message: string): void {
            ToastService.show(message, "check_circle")
        }

        function addWidget(type: string): void {
            DesktopWidgets.add(type)
        }

        function reloadLyrics(): void {
            LyricsService.reload()
        }

        function lyricsStatus(): string {
            return LyricsService.status
        }

        function lyricsDemo(): void {
            LyricsService.startDemo()
        }

        function lyricsStopDemo(): void {
            LyricsService.stopDemo()
        }

        function lyricsLine(): string {
            return LyricsService.lineAt(LyricsService.activeIndex)
        }

        function lyricsSynced(): bool {
            return LyricsService.synced
        }

        function wallpaperRefresh(): void {
            WallpaperService.refresh()
        }

        function wallpaperRandom(): void {
            WallpaperService.random()
        }

        function wallpaperNext(): void {
            WallpaperService.next()
        }

        function wallpaperPrev(): void {
            WallpaperService.prev()
        }

        function wallpaperPicker(): void {
            WallpaperService.picker()
        }

        function wallpaperMixer(): void {
            WallpaperService.mixer()
        }

        function wallpaperCurrent(): string {
            return WallpaperService.currentName
        }

        function screenshotRegion(): void {
            ScreenshotService.start()
        }

        function screenshotCancel(): void {
            ScreenshotService.cancel()
        }

        function screenshotSelecting(): bool {
            return ScreenshotService.selecting
        }

        function screenshotLastPath(): string {
            return ScreenshotService.lastSavedPath
        }

        function screenshotCapture(x: int, y: int, w: int, h: int): void {
            ScreenshotService.capture(x, y, w, h)
        }
    }
}
