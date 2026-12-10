import Quickshell
import Quickshell.Hyprland
import QtQuick
import qs.modules.bar

ShellRoot {
    id: root

    // Keep the shell entry point focused on global shell services and lifecycle.
    BarShell {}
}
