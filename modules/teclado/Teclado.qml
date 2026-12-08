import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import QtQuick

Rectangle {
    id: root

    // Nombre largo del layout actual, como lo da Hyprland: "English (US)"
    property string nombre: ""

    // Tabla que traduce nombre largo a código corto: "English (US)" -> "us"
    property var codigos: ({})

    readonly property string codigo: codigos[nombre] ?? nombre

    implicitWidth: texto.implicitWidth + 16
    implicitHeight: 28
    radius: 14
    color: area.containsMouse ? "#313244" : "transparent"

    Behavior on color {
        ColorAnimation { duration: 150 }
    }

    Text {
        id: texto
        anchors.centerIn: parent
        text: root.codigo
        color: "white"
        font.pixelSize: 14
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        onClicked: Quickshell.execDetached(["hyprctl", "switchxkblayout", "all", "next"])
    }

    // 1) Lee una sola vez la tabla de nombres y códigos del sistema
    Process {
        command: ["cat", "/usr/share/X11/xkb/rules/base.lst"]
        running: true

        stdout: StdioCollector {
            id: lista

            onStreamFinished: {
                const tabla = {}
                let seccion = ""

                for (const crudo of lista.text.split("\n")) {
                    const linea = crudo.trim()

                    if (linea.startsWith("!")) {
                        seccion = linea.substring(1).trim()
                        continue
                    }

                    if (seccion === "layout") {
                        const m = linea.match(/^(\S+)\s+(.+)$/)
                        if (m) tabla[m[2]] = m[1]
                    } else if (seccion === "variant") {
                        const m = linea.match(/^(\S+)\s+(\S+):\s+(.+)$/)
                        if (m) tabla[m[3]] = m[2]
                    }
                }

                root.codigos = tabla
            }
        }
    }

    // 2) Al arrancar, pregunta cuál es el layout activo
    Process {
        command: ["hyprctl", "-j", "devices"]
        running: true

        stdout: StdioCollector {
            id: dispositivos

            onStreamFinished: {
                try {
                    const teclados = JSON.parse(dispositivos.text).keyboards
                    const principal = teclados.find(t => t.main) ?? teclados[0]
                    root.nombre = principal.active_keymap
                } catch (e) {
                    console.warn("Teclado: no pude leer hyprctl devices", e)
                }
            }
        }
    }

    // 3) Hyprland avisa con un evento cada vez que el layout cambia
    Connections {
        target: Hyprland

        function onRawEvent(event) {
            if (event.name === "activelayout") {
                const coma = event.data.indexOf(",")
                root.nombre = event.data.substring(coma + 1).trim()
            }
        }
    }
}
