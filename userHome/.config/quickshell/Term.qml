pragma Singleton

import Quickshell
import Quickshell.Hyprland
import QtQuick

// The temporary terminal (SUPER + N, T): a real Alacritty window that Hyprland floats in
// the bar's terminal divot (shell.qml, termSplit). Quickshell can't host a terminal, so
// the bar opens the divot and launches the window into it with Hyprland rules (size,
// place, slide in from the left); closing the space kills it. If the shell exits on its
// own (exit, Ctrl-D), the window closes and so does the space.
Singleton {
    id: root

    readonly property string windowClass: "quickshell-term"
    property string address: ""          // Hyprland's address for the window, "" when none
    readonly property bool running: address !== ""

    // Launch the terminal at x, y (logical px on the focused monitor) with this outer size.
    // Hyprland draws the border outside the window, so the window itself is inset by it.
    function spawn(x: real, y: real, w: real, h: real, radius: int, border: int): void {
        if (running) return
        const r = v => Math.round(v)
        const rules = [
            "float = true",
            "pin = true",                       // follows you across workspaces while open
            `size = "${r(w - 2 * border)} ${r(h - 2 * border)}"`,
            `move = "${r(x + border)} ${r(y + border)}"`,
            `animation = "slide left"`,         // out of the bar's side, and back in
            `rounding = ${radius}`,
            `border_size = ${border}`,
        ].join(", ")
        Quickshell.execDetached(["hyprctl", "dispatch",
            `hl.dsp.exec_cmd("alacritty --class ${windowClass} -o window.opacity=${Theme.termOpacity}", { ${rules} })`])
    }

    function close(): void {
        Quickshell.execDetached(["pkill", "-f", "--", `--class ${windowClass}`])
    }

    // openwindow>>ADDRESS,WORKSPACE,CLASS,TITLE   closewindow>>ADDRESS
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "openwindow") {
                const [addr, , cls] = event.data.split(",")
                if (cls === root.windowClass) root.address = addr
            } else if (event.name === "closewindow" && event.data === root.address) {
                root.address = ""
                if (Focus.space === "terminal") Focus.close()
            }
        }
    }
}
