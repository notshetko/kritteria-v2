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

ShellRoot {
    id: root

    // KRITTERIA_TEST vacío => shell normal.
    //   "1" / "widgets" => ventana de prueba de widgets.
    //   "lock"          => preview del lockscreen (ventana flotante, sin bloquear).
    //   "overview"      => preview del overview/launcher abierto al iniciar.
    readonly property string testMode: Quickshell.env("KRITTERIA_TEST") ?? ""

    // Fuerza la carga del singleton de tema (colores de skwd-wall-v2 en vivo).
    Item {
        visible: false
        readonly property color loadedAccent: Theme.accent
    }

    Component.onCompleted: {
        if (root.testMode === "overview")
            OverviewState.show()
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
    }
}
