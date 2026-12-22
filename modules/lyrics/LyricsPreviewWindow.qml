pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.config
import qs.services
import qs.modules.lyrics

FloatingWindow {
    id: win

    title: "Kritteria Lyrics Preview"
    implicitWidth: 1100
    implicitHeight: 620
    color: Theme.background

    Component.onCompleted: LyricsService.startDemo()
    Component.onDestruction: LyricsService.stopDemo()

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.surfaceContainerLow }
            GradientStop { position: 1.0; color: Theme.background }
        }
    }

    LyricsWidget {
        anchors.fill: parent
        anchors.margins: 20
        editing: true
        config: ({
            showSource: true,
            enableBlur: true,
            enableBounce: true,
            enableBackground: true,
            enableGlitch: true,
            enableParticles: true,
            enableKaraokeBall: true,
            enableWaveLetters: false,
            bounceIntensity: 0.55,
            lyricFontWeight: 750,
            waveIntensity: 0.38,
            waveSpeed: 1.0,
            cloudOpacity: 0.42,
            accentMode: "album"
        })
    }
}
