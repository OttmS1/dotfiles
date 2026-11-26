pragma Singleton

import Quickshell
import Quickshell.Services.Pipewire
import QtQuick

// Master volume: the default PipeWire output (the same one `wpctl ... @DEFAULT_AUDIO_SINK@` uses)
Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property real volume: sink?.audio?.volume ?? 0     // 0..1 (can exceed 1 if boosted elsewhere)
    readonly property bool muted: sink?.audio?.muted ?? false

    // "muted", "low", "medium" or "loud"
    readonly property string level: muted || volume <= 0 ? "muted"
                                  : volume < 1 / 3      ? "low"
                                  : volume < 2 / 3      ? "medium"
                                  :                       "loud"

    // Nerd Font speaker glyphs for each level
    readonly property string icon: String.fromCodePoint({
        muted:  0xF075F,   // nf-md-volume_off
        low:    0xF057F,   // nf-md-volume_low
        medium: 0xF0580,   // nf-md-volume_medium
        loud:   0xF057E,   // nf-md-volume_high
    }[level])

    // Change volume by delta (e.g. 0.05). Stops at 0 and 100% (or the current
    // level, if something else already boosted it past 100%).
    function adjust(delta: real): void {
        if (!sink?.audio) return
        sink.audio.volume = Math.max(0, Math.min(Math.max(1, volume), volume + delta))
    }

    function toggleMute(): void {
        if (sink?.audio) sink.audio.muted = !sink.audio.muted
    }

    // Keeps the sink's volume/mute properties live
    PwObjectTracker { objects: [root.sink] }
}
