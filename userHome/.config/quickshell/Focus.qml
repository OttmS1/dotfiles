pragma Singleton

import Quickshell
import Quickshell.Hyprland
import QtQuick

// Focus API: which "space" the shell is showing.
// SUPER + N, N pins the bar on screen (qs ipc call focus pin toggles it).
//
// Driven by the focus keys in hyprland.lua: SUPER + N enters the "focus"
// submap, then a letter picks a space (C = clock, V = volume, M = system monitor, S = Spotify, B = Bluetooth, I = Wi-Fi, W = themeux, T = temporary terminal). The IpcHandler in
// shell.qml exposes:
//
//   qs ipc call focus cycle          none -> spaces[0] -> ... -> last -> none
//   qs ipc call focus toggle <name>  show <name>, or hide it if already shown
//   qs ipc call focus open <name>    show <name>
//   qs ipc call focus close          hide whatever is shown
//   qs ipc call focus current        print the shown space ("" if none)
//
// To build a space: add its name to `spaces`, show something with
//   visible: Focus.space === "<name>"
// and give it a letter in the "focus" submap in hyprland.lua.
Singleton {
    id: root

    // Known spaces, in the order `cycle` steps through them
    property list<string> spaces: ["clock", "volume", "sysmon", "spotify", "bluetooth", "wifi", "themeux", "terminal"]

    // The space being shown, or "" when none is
    property string space: ""
    readonly property bool active: space !== ""

    // Bar kept on screen (SUPER + N, N toggles it)
    property bool pinned: false
    function pin(): void { pinned = !pinned }

    // True while the "focus" submap is active (SUPER + N pressed, no letter yet)
    property bool leader: false
    // The bar is shown while the leader is pending or a space is open. Showing is
    // immediate; hiding waits a moment, so the gap between leaving the submap and the
    // picked space opening (the two arrive separately, in either order) never hides it.
    readonly property bool wanted: leader || active || pinned
    property bool shown: false
    onWantedChanged: {
        if (wanted) { hideDelay.stop(); shown = true }
        else hideDelay.restart()
    }
    Timer {
        id: hideDelay
        interval: 250
        onTriggered: root.shown = root.wanted
    }

    Connections {
        target: Hyprland
        // Hyprland sends "submap>>focus" on entering and "submap>>" on reset
        function onRawEvent(event) {
            if (event.name === "submap") root.leader = event.data === "focus"
        }
    }

    function open(name: string): void {
        if (!spaces.includes(name)) {
            console.warn(`Focus: unknown space "${name}" (known: ${spaces.join(", ")})`)
            return
        }
        space = name
    }

    function close(): void {
        space = ""
    }

    function toggle(name: string): void {
        if (space === name) close()
        else open(name)
    }

    function cycle(): void {
        if (spaces.length === 0) return
        const i = spaces.indexOf(space)
        // Past the last space, wrap back to nothing shown
        space = i === spaces.length - 1 ? "" : spaces[i + 1]
    }
}
