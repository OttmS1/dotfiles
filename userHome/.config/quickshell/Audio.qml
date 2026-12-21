pragma Singleton

import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Io
import QtQuick

// Master volume: the default PipeWire output (the same one `wpctl ... @DEFAULT_AUDIO_SINK@` uses).
// Also the profile of the "Built-in Audio" card (as pulsemixer names it), through pactl.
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

    // ── Built-in Audio card profile ───────────────────────────────────────
    readonly property string builtinCardName: "Built-in Audio"   // device.description
    property string builtinCard: ""          // e.g. alsa_card.pci-0000_00_1f.3 ("" if not found)
    property string builtinProfile: ""       // active profile id, e.g. "pro-audio" / "off"
    property string builtinProfileText: ""   // its description, e.g. "Pro Audio"

    // Pro Audio -> Off; Off (or any other profile) -> Pro Audio
    function toggleBuiltinProfile(): void {
        if (!builtinCard || setProfile.running) return
        setProfile.command = ["pactl", "set-card-profile", builtinCard,
                              builtinProfile === "pro-audio" ? "off" : "pro-audio"]
        setProfile.running = true
    }

    Process { id: setProfile; onExited: cards.running = true }

    Process {
        id: cards
        running: true
        command: ["pactl", "-f", "json", "list", "cards"]
        stdout: StdioCollector {
            onStreamFinished: {
                let list
                try { list = JSON.parse(text) } catch (e) { return }
                const card = list.find(c => c.properties?.["device.description"] === root.builtinCardName)
                root.builtinCard = card?.name ?? ""
                root.builtinProfile = card?.active_profile ?? ""
                root.builtinProfileText = card?.profiles?.[root.builtinProfile]?.description ?? root.builtinProfile
            }
        }
    }

    // Re-read the cards whenever one changes (profile switched elsewhere, e.g. in pulsemixer)
    Process {
        id: subscribe
        running: true
        command: ["pactl", "subscribe"]
        stdout: SplitParser {
            onRead: line => { if (line.includes(" on card ") && !cards.running) cards.running = true }
        }
        // pipewire-pulse restarted: start listening again
        onExited: restartSubscribe.start()
    }
    Timer {
        id: restartSubscribe
        interval: 2000
        onTriggered: { subscribe.running = true; cards.running = true }
    }
}
