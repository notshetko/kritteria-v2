import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Mpris
import QtQuick
import qs.modules.reloj
import qs.modules.workspaces
import qs.modules.teclado
import qs.modules.botones

ShellRoot {
    id: root

    // Qué reproductor mostramos: el que esté sonando, o el primero que haya
    property var jugador: {
        const lista = Mpris.players.values
        return lista.find(p => p.isPlaying) ?? lista[0] ?? null
    }

    // Los números que escupe cava (una altura por cada barrita)
    property var puntos: []

    Process {
        id: cava
        command: ["cava", "-p", Quickshell.env("HOME") + "/.config/quickshell/kritteria-v2/cava.conf"]
        running: root.jugador?.isPlaying ?? false

        stdout: SplitParser {
            onRead: linea => {
                root.puntos = linea.split(";").map(p => parseFloat(p)).filter(p => !isNaN(p))
            }
        }

        onRunningChanged: {
            if (!running) root.puntos = []
        }
    }

    FloatingWindow {
        title: "Kritteria v2 (prueba)"
        implicitWidth: 1800
        implicitHeight: 56
        color: "#11111b"

        // Grupo izquierdo: workspaces, especiales y ventana activa
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            width: 460
            height: 40
            radius: 20
            color: "#1e1e2e"

            Row {
                anchors.left: parent.left
                anchors.leftMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                spacing: 14

                Workspaces {
                    anchors.verticalCenter: parent.verticalCenter
                }

                SpecialWorkspaces {
                    anchors.verticalCenter: parent.verticalCenter
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 230

                    Text {
                        width: parent.width
                        text: ToplevelManager.activeToplevel?.appId ?? ""
                        color: "#a6adc8"
                        font.pixelSize: 10
                        elide: Text.ElideRight
                    }

                    Text {
                        width: parent.width
                        text: ToplevelManager.activeToplevel?.title ?? "Escritorio"
                        color: "white"
                        font.pixelSize: 13
                        elide: Text.ElideRight
                    }
                }
            }
        }

        // Grupo central: reloj y música
        Rectangle {
            anchors.centerIn: parent
            width: fila.implicitWidth + 32
            height: 40
            radius: 20
            color: "#1e1e2e"

            Row {
                id: fila
                anchors.centerIn: parent
                spacing: 12

                Reloj {
                    anchors.verticalCenter: parent.verticalCenter
                }

                // Separador
                Rectangle {
                    visible: root.jugador !== null
                    anchors.verticalCenter: parent.verticalCenter
                    width: 1
                    height: 20
                    color: "#45475a"
                }

                // Portada
                Image {
                    visible: root.jugador !== null
                    anchors.verticalCenter: parent.verticalCenter
                    width: 30
                    height: 30
                    source: root.jugador?.trackArtUrl ?? ""
                    sourceSize.width: 60
                    sourceSize.height: 60
                    fillMode: Image.PreserveAspectCrop
                }

                // Artista y canción
                Column {
                    visible: root.jugador !== null
                    anchors.verticalCenter: parent.verticalCenter
                    width: 150

                    Text {
                        width: parent.width
                        text: root.jugador?.trackArtist ?? ""
                        color: "white"
                        font.pixelSize: 13
                        elide: Text.ElideRight
                    }

                    Text {
                        width: parent.width
                        text: root.jugador?.trackTitle ?? ""
                        color: "#a6adc8"
                        font.pixelSize: 10
                        elide: Text.ElideRight
                    }
                }

                // Botón pausa / reproducir
                Rectangle {
                    visible: root.jugador !== null
                    anchors.verticalCenter: parent.verticalCenter
                    width: 44
                    height: 28
                    radius: 14
                    color: "#8e7cc3"

                    Text {
                        anchors.centerIn: parent
                        text: root.jugador?.isPlaying ? "pause" : "play_arrow"
                        font.family: "Material Symbols Rounded"
                        font.pixelSize: 20
                        color: "white"
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.jugador?.togglePlaying()
                    }
                }

                // Botón siguiente
                Text {
                    visible: root.jugador !== null
                    anchors.verticalCenter: parent.verticalCenter
                    text: "skip_next"
                    font.family: "Material Symbols Rounded"
                    font.pixelSize: 20
                    color: "white"

                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.jugador?.next()
                    }
                }

                // Visualizador de audio
                Row {
                    visible: root.jugador !== null
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 3

                    Repeater {
                        model: 20

                        Rectangle {
                            required property int index

                            anchors.verticalCenter: parent.verticalCenter
                            width: 3
                            height: {
                                if (!(root.jugador?.isPlaying ?? false) || root.puntos.length === 0)
                                    return 3
                                const valor = root.puntos[index] ?? 0
                                return Math.max(3, valor / 1000 * 24)
                            }
                            radius: 1.5
                            color: "white"
                            opacity: root.jugador?.isPlaying ? 0.85 : 0.3

                            Behavior on height {
                                NumberAnimation { duration: 80 }
                            }
                        }
                    }
                }
            }
        }

        // Grupo derecho: teclado y botones de utilidad
        Rectangle {
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            width: derecha.implicitWidth + 32
            height: 40
            radius: 20
            color: "#1e1e2e"

            Row {
                id: derecha
                anchors.centerIn: parent
                spacing: 10

                Teclado {
                    anchors.verticalCenter: parent.verticalCenter
                }

                BotonesUtilidad {
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }
    }
}
