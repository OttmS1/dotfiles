pragma Singleton

import Quickshell
import QtQuick

// Focus API: which "space" the shell is showing.
//
// Driven by the focus keys in hyprland.lua: SUPER + N enters the "focus"
// submap, then a letter picks a space (C = clock, V = volume, M = system monitor). The IpcHandler in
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
    property list<string> spaces: ["clock", "volume", "sysmon"]

    // The space being shown, or "" when none is
    property string space: ""
    readonly property bool active: space !== ""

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
