pragma ComponentBehavior: Bound

import QtQuick
import qs.config

Rectangle {
    id: root

    property string source: ""
    property real size: 28

    implicitWidth: size
    implicitHeight: size
    width: size
    height: size
    radius: Math.max(6, size * 0.28)
    color: Theme.controlBackground
    clip: true

    Text {
        anchors.centerIn: parent
        visible: cover.status !== Image.Ready
        text: "music_note"
        font.family: Config.options.appearance.iconFontFamily
        font.pixelSize: Math.max(12, Math.round(root.size * 0.48))
        color: Theme.textSecondary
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
