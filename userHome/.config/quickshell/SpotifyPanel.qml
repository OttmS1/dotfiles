import Quickshell.Services.Mpris
import QtQuick
import QtQuick.Effects

// Content of the Spotify tab: album art, title, artist, progress. While the tab
// is open it has the keyboard:
//   space p   play / pause
//   h / l     previous / next track
//   H / L     seek back / forward 10s
//   j / k     player volume down / up 5%
//   z         shuffle on / off
//   r         repeat: off -> playlist -> track
//   esc q s   close
Row {
    id: panel
    spacing: 6

    // The monitor's scale, so the art's outline lands on whole pixels (see GradientStroke)
    property real pxScale: 1

    Keys.onPressed: event => {
        const shift = event.modifiers & Qt.ShiftModifier
        switch (event.key) {
        case Qt.Key_Space:
        case Qt.Key_P: Spotify.togglePlaying(); break
        case Qt.Key_H: shift ? Spotify.seek(-10) : Spotify.previous(); break
        case Qt.Key_L: shift ? Spotify.seek(10) : Spotify.next(); break
        case Qt.Key_J: Spotify.adjustVolume(-0.05); break
        case Qt.Key_K: Spotify.adjustVolume(0.05); break
        case Qt.Key_Z: Spotify.toggleShuffle(); break
        case Qt.Key_R: Spotify.cycleLoop(); break
        case Qt.Key_Escape:
        case Qt.Key_Q:
        case Qt.Key_S: Focus.close(); break
        default: return
        }
        event.accepted = true
    }

    // Not running: one row explaining why the tab is empty
    Text {
        visible: !Spotify.running
        height: Theme.podHeight
        verticalAlignment: Text.AlignVCenter
        text: "Spotify isn't running"
        color: Theme.muted
        font { family: Theme.font; pixelSize: Theme.podFontSize }
    }

    // Album art: rounded, with an outline like the bar's (GradientStroke), centred
    // on the three text rows
    Item {
        visible: Spotify.running
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.spotifyArtSize
        height: Theme.spotifyArtSize

        // Shown where the art hasn't loaded (or there is none)
        Rectangle {
            anchors.fill: parent
            radius: Theme.spotifyArtRadius
            color: Theme.bg
        }

        Image {
            id: art
            anchors.fill: parent
            visible: false
            source: Spotify.artUrl
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            sourceSize { width: Theme.spotifyArtSize * 2; height: Theme.spotifyArtSize * 2 }
        }

        // The art's shape: a rounded rectangle (clip alone only cuts square corners)
        Rectangle {
            id: artMask
            anchors.fill: parent
            visible: false
            layer.enabled: true
            radius: Theme.spotifyArtRadius
            color: "white"
        }

        MultiEffect {
            anchors.fill: parent
            source: art
            maskEnabled: true
            maskSource: artMask
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1
        }

        GradientStroke {
            anchors.fill: parent
            radius: Theme.spotifyArtRadius
            pixelScale: panel.pxScale
        }
    }

    Column {
        visible: Spotify.running

        Text {
            width: Theme.spotifyTextWidth
            height: Theme.podHeight
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            text: Spotify.title
            color: Theme.accent
            font { family: Theme.font; pixelSize: Theme.podFontSize; bold: true }
        }

        Text {
            width: Theme.spotifyTextWidth
            height: Theme.podHeight
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            text: [Spotify.artist, Spotify.album].filter(s => s).join("  ·  ")
            color: Theme.fg
            font { family: Theme.font; pixelSize: Theme.podFontSize }
        }

        // Progress bar, time, and the play / shuffle / repeat state
        Row {
            height: Theme.podHeight
            spacing: 6

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: String.fromCodePoint(Spotify.playing ? 0xF04B : 0xF04C)   // nf-fa-play / pause
                color: Theme.fg
                font { family: Theme.font; pixelSize: Theme.podFontSize }
            }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.spotifyBarWidth
                height: 4
                radius: 2
                color: Theme.bg

                Rectangle {
                    width: Spotify.length > 0 ? parent.width * Math.min(1, Spotify.position / Spotify.length) : 0
                    height: parent.height
                    radius: parent.radius
                    color: Theme.accent
                }
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: `${Spotify.time(Spotify.position)} / ${Spotify.time(Spotify.length)}`
                color: Theme.muted
                font { family: Theme.font; pixelSize: Theme.podFontSize }
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: String.fromCodePoint(0xF074)   // nf-fa-random
                color: Spotify.shuffle ? Theme.accent : Theme.muted
                font { family: Theme.font; pixelSize: Theme.podFontSize }
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                // nf-md-repeat / repeat_once / repeat_off
                text: String.fromCodePoint(Spotify.loopState === MprisLoopState.Playlist ? 0xF0456
                                         : Spotify.loopState === MprisLoopState.Track    ? 0xF0458
                                         :                                                 0xF0457)
                color: Spotify.loopState !== MprisLoopState.None ? Theme.accent : Theme.muted
                font { family: Theme.font; pixelSize: Theme.podFontSize }
            }
        }
    }
}
