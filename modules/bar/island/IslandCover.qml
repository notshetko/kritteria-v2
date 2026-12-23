pragma ComponentBehavior: Bound

import QtQuick
import qs.config

Rectangle {
    id: root

    property string source: ""
    property real size: 28
    property real radius: Math.max(6, size * 0.28)

    implicitWidth: size
    implicitHeight: size
    width: size
    height: size
    color: Theme.glassCard
    clip: true

    // Sombra suave y borde para integrar la carátula con el fondo desenfocado.
    border.width: 1
    border.color: Qt.rgba(1, 1, 1, 0.10)

    Text {
        anchors.centerIn: parent
        visible: cover.status !== Image.Ready
        text: "music_note"
        font.family: Config.options.appearance.iconFontFamily
        font.pixelSize: Math.max(12, Math.round(root.size * 0.48))
        color: Theme.glassTextSecondary
    }

    Image {
        id: cover
        anchors.fill: parent
        source: root.source
        sourceSize.width: Math.max(1, Math.round(root.size * 2))
        sourceSize.height: Math.max(1, Math.round(root.size * 2))
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        visible: status === Image.Ready
    }
}
