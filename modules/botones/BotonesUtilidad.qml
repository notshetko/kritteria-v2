import Quickshell
import Quickshell.Io
import QtQuick

Row {
    id: root
    spacing: 4

    // ¿Hay una grabación en curso?
    property bool grabando: false

    // Receta para grabar: si ya graba, para; si no, elige zona y empieza
    readonly property string scriptGrabar: `
        if pgrep -x wf-recorder > /dev/null; then
            pkill -x wf-recorder
        else
            region="$(slurp)" || exit 1
            mkdir -p "$HOME/Videos"
            wf-recorder --pixel-format yuv420p -g "$region" -f "$HOME/Videos/grabacion_$(date +%Y-%m-%d_%H.%M.%S).mp4"
        fi
    `

    // Cada segundo pregunta si wf-recorder está corriendo
    Timer {
        interval: 1000
        repeat: true
        running: true
        onTriggered: revisar.running = true
    }

    Process {
        id: revisar
        command: ["pgrep", "-x", "wf-recorder"]
        onExited: (codigo, estado) => root.grabando = (codigo === 0)
    }

    BotonIcono {
        icono: "screenshot_region"
        onClic: Quickshell.execDetached(["qs", "-c", "end4-pC", "ipc", "call", "region", "screenshot"])    }

    BotonIcono {
        icono: "colorize"
        onClic: Quickshell.execDetached(["hyprpicker", "-a"])
    }

    BotonIcono {
        icono: root.grabando ? "stop_circle" : "screen_record"
        resaltado: root.grabando
        onClic: Quickshell.execDetached(["bash", "-c", root.scriptGrabar])
    }
}
