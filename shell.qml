import Quickshell
import Quickshell.Io
import QtQuick
import qs.config
import qs.services
import qs.modules.bar
import qs.modules.desktop
import qs.modules.lock

ShellRoot {
    id: root

    // KRITTERIA_TEST vacío => shell normal.
    //   "1" / "widgets" => ventana de prueba de widgets.
    //   "lock"          => preview del lockscreen (ventana flotante, sin bloquear).
    readonly property string testMode: Quickshell.env("KRITTERIA_TEST") ?? ""

    // Fuerza la carga del singleton de tema (colores de skwd-wall-v2 en vivo).
    Item {
        visible: false
        readonly property color loadedAccent: Theme.accent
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
    }
}
