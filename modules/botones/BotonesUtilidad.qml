pragma ComponentBehavior: Bound

import Quickshell
import QtQuick
import qs.services

Grid {
    id: root

    property bool vertical: false

    columns: vertical ? 1 : 3
    spacing: 4
    verticalItemAlignment: Grid.AlignVCenter
    horizontalItemAlignment: Grid.AlignHCenter

    BotonIcono {
        icono: "screenshot_region"
        tooltip: "Captura por región"
        onClic: RecorderService.takeRegionScreenshot()
    }

    BotonIcono {
        icono: "colorize"
        tooltip: "Cuentagotas"
        onClic: Quickshell.execDetached(["hyprpicker", "-a"])
    }

    BotonIcono {
        icono: RecorderService.recording ? "stop_circle" : "screen_record"
        tooltip: RecorderService.recording ? "Detener grabación" : "Grabar pantalla"
        resaltado: RecorderService.recording
        peligro: RecorderService.recording
        onClic: RecorderService.toggleRecording()
    }
}
