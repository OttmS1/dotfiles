pragma Singleton

import Quickshell
import Quickshell.Services.Mpris
import QtQuick

// The official Spotify app as seen over MPRIS (bus name org.mpris.MediaPlayer2.spotify).
// Any other player with "spotify" in its name (e.g. spotify_player) is a fallback.
// `player` is null while Spotify isn't running.
Singleton {
    id: root

    readonly property MprisPlayer player: {
        const players = Mpris.players.values
        return players.find(p => p.dbusName === "org.mpris.MediaPlayer2.spotify")
            ?? players.find(p => `${p.dbusName} ${p.identity}`.toLowerCase().includes("spotify"))
            ?? null
    }
    readonly property bool running: player !== null
    readonly property bool playing: player?.isPlaying ?? false

    readonly property string title: player?.trackTitle || "Nothing playing"
    readonly property string artist: player?.trackArtist ?? ""
    readonly property string album: player?.trackAlbum ?? ""
    readonly property string artUrl: player?.trackArtUrl ?? ""

    // Seconds. MPRIS doesn't push position updates, so `tracking` turns on a timer
    // that asks for it (the pod sets this while it's open).
    property bool tracking: false
    readonly property real position: player?.position ?? 0
    readonly property real length: player?.length ?? 0

    readonly property bool shuffle: player?.shuffle ?? false
    readonly property int loopState: player?.loopState ?? MprisLoopState.None
    readonly property real volume: player?.volume ?? 0

    function togglePlaying(): void { if (player?.canTogglePlaying) player.togglePlaying() }
    function next(): void { if (player?.canGoNext) player.next() }
    function previous(): void { if (player?.canGoPrevious) player.previous() }
    function seek(seconds: real): void { if (player?.canSeek) player.seek(seconds) }

    function adjustVolume(delta: real): void {
        if (player?.volumeSupported) player.volume = Math.max(0, Math.min(1, volume + delta))
    }
    function toggleShuffle(): void {
        if (player?.shuffleSupported) player.shuffle = !player.shuffle
    }
    // none -> playlist -> track -> none
    function cycleLoop(): void {
        if (!player?.loopSupported) return
        player.loopState = loopState === MprisLoopState.None     ? MprisLoopState.Playlist
                         : loopState === MprisLoopState.Playlist ? MprisLoopState.Track
                         :                                         MprisLoopState.None
    }
    // "1:05" / "12:34"
    function time(seconds: real): string {
        const s = Math.max(0, Math.floor(seconds))
        return `${Math.floor(s / 60)}:${String(s % 60).padStart(2, "0")}`
    }

    Timer {
        running: root.tracking && root.playing
        interval: 1000
        repeat: true
        triggeredOnStart: true
        onTriggered: root.player?.positionChanged()
    }
}
