import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Effects

// Theme-change transition: a second quickshell instance, separate from the bar, because
// `themeux apply` restarts the bar (hooks.toml) and an overlay drawn by the bar would die
// with it. Run as `qs -p ~/.config/quickshell/transition`; the bar starts it if it isn't
// running (shell.qml) and the themeux hook leaves it alive.
//
//   1. start(): the theme picker calls in with the theme and the reveal origin (centre of
//      the selected thumbnail, in global logical px)
//   2. grim screenshots every monitor; each gets a fullscreen overlay showing its shot, so
//      the screen looks frozen
//   3. themeux apply <theme> runs behind the freeze (the bar restarts, colors change, ...)
//   4. the new bar calls ready() with its border colors once it has loaded
//   5. a circle grows from the origin and cuts the frozen shot away, revealing the new
//      theme, with a ring in the new border color on its edge
//
//   qs -p ~/.config/quickshell/transition ipc call transition start <screen> <x> <y> <theme> <color> <color>
//   qs -p ~/.config/quickshell/transition ipc call transition ready <color> <color>
ShellRoot {
    id: root

    readonly property int revealMs: 750
    readonly property int readyDelayMs: 300      // let the new bar map and fade in first
    readonly property int fallbackMs: 2500       // no ready() after the apply: reveal anyway
    readonly property real ringWidth: 2

    // idle -> capture -> cover -> apply -> reveal -> idle
    property string phase: "idle"
    property string theme: ""
    property real originX: 0                     // global logical px
    property real originY: 0
    property color ring1: "white"
    property color ring2: "white"
    property string stamp: ""                    // new file names each time: no stale image cache
    property int loaded: 0
    property bool applied: false
    property bool barReady: false
    property bool barRestarting: false           // the apply ran the quickshell hook
    property real progress: 0                    // 0 = all frozen, 1 = all revealed

    // Distance from the origin to the farthest corner of any screen: the circle's final radius
    readonly property real maxRadius: {
        let r = 0
        for (const s of Quickshell.screens)
            for (const cx of [s.x, s.x + s.width])
                for (const cy of [s.y, s.y + s.height])
                    r = Math.max(r, Math.hypot(cx - originX, cy - originY))
        return r + ringWidth * 2
    }

    readonly property string shotDir: Quickshell.env("XDG_RUNTIME_DIR") || "/tmp"
    function shotPath(name: string): string {
        return `${shotDir}/themeux-transition-${stamp}-${name}.ppm`
    }

    IpcHandler {
        target: "transition"

        function start(screen: string, x: real, y: real, theme: string, c1: string, c2: string): void {
            if (root.phase !== "idle") return
            root.theme = theme
            root.originX = x
            root.originY = y
            root.ring1 = c1 || root.ring1
            root.ring2 = c2 || root.ring2
            root.stamp = Date.now().toString()
            root.loaded = 0
            root.applied = false
            root.barReady = false
            root.barRestarting = false
            root.progress = 0
            root.phase = "capture"
            capture.command = ["sh", "-c", `
                rm -f "$1"/themeux-transition-*.ppm
                dir=$1 stamp=$2; shift 2
                # ppm: no compression, ~20ms a monitor (png takes ~600ms)
                for n in "$@"; do grim -t ppm -o "$n" "$dir/themeux-transition-$stamp-$n.ppm"; done`,
                "sh", root.shotDir, root.stamp, ...Quickshell.screens.map(s => s.name)]
            capture.running = true
        }

        // The (new) bar has loaded. Ignored unless a transition is waiting on it.
        function ready(c1: string, c2: string): void {
            if (root.phase !== "apply") return
            root.ring1 = c1 || root.ring1
            root.ring2 = c2 || root.ring2
            root.barReady = true
            root.maybeReveal()
        }
    }

    Process {
        id: capture
        onExited: code => {
            if (code !== 0) { console.warn("transition: grim failed"); root.finish(); root.plainApply(); return }
            root.phase = "cover"                  // overlays appear; apply once all shots are drawn
        }
    }

    function shotLoaded(): void {
        if (phase !== "cover") return
        if (++loaded >= Quickshell.screens.length) coverDrawn.restart()
    }

    // One more frame so the shots are on screen before anything changes underneath
    Timer {
        id: coverDrawn
        interval: 50
        onTriggered: {
            root.phase = "apply"
            // ~/.local/bin on PATH: this instance may have been started with the login PATH
            // (Hyprland's), which lacks it, and themeux lives there
            apply.command = ["sh", "-c", 'PATH="$HOME/.local/bin:$PATH"; qs ipc call focus close >/dev/null 2>&1; themeux apply "$1"', "sh", root.theme]
            apply.running = true
        }
    }

    Process {
        id: apply
        // themeux lists the hooks it ran; without "quickshell:" the bar isn't restarting
        // (nothing of it changed, e.g. the same theme again) and no ready() will come
        stdout: SplitParser { onRead: line => { if (/^\s*quickshell:/.test(line)) root.barRestarting = true } }
        stderr: StdioCollector { onStreamFinished: if (text.trim()) console.warn("transition: themeux:", text.trim()) }
        onExited: code => {
            root.applied = true
            if (code !== 0 || !root.barRestarting) root.barReady = true
            else fallback.restart()
            root.maybeReveal()
        }
    }

    function plainApply(): void {
        Quickshell.execDetached(["sh", "-c", 'PATH="$HOME/.local/bin:$PATH" exec themeux apply "$1"', "sh", theme])
    }

    function maybeReveal(): void {
        if (phase === "apply" && applied && barReady) { fallback.stop(); readyDelay.restart() }
    }

    Timer { id: readyDelay; interval: root.readyDelayMs; onTriggered: root.reveal() }
    Timer { id: fallback; interval: root.fallbackMs; onTriggered: root.reveal() }

    function reveal(): void {
        if (phase !== "apply") return
        phase = "reveal"
        revealAnim.restart()
    }

    function finish(): void {
        phase = "idle"
        progress = 0
        Quickshell.execDetached(["sh", "-c", 'rm -f "$1"/themeux-transition-*.ppm', "sh", shotDir])
    }

    NumberAnimation {
        id: revealAnim
        target: root
        property: "progress"
        from: 0; to: 1
        duration: root.revealMs
        easing.type: Easing.InOutCubic
        onFinished: root.finish()
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win
            required property var modelData
            screen: modelData
            visible: root.phase === "cover" || root.phase === "apply" || root.phase === "reveal"
            color: "transparent"

            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "themeux-transition"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            exclusionMode: ExclusionMode.Ignore
            anchors { left: true; right: true; top: true; bottom: true }

            // The circle in this screen's coordinates
            readonly property real cx: root.originX - modelData.x
            readonly property real cy: root.originY - modelData.y
            readonly property real radius: root.progress * root.maxRadius

            Image {
                id: shot
                anchors.fill: parent
                visible: false
                source: win.visible ? `file://${root.shotPath(win.modelData.name)}` : ""
                cache: false
                smooth: true
                onStatusChanged: if (status === Image.Ready) root.shotLoaded()
            }

            // White disc = the part already revealed
            Item {
                id: hole
                anchors.fill: parent
                visible: false
                layer.enabled: true

                Rectangle {
                    x: win.cx - win.radius
                    y: win.cy - win.radius
                    width: win.radius * 2
                    height: width
                    radius: win.radius
                    color: "white"
                }
            }

            // The frozen shot everywhere outside the disc
            MultiEffect {
                anchors.fill: parent
                source: shot
                maskEnabled: true
                maskSource: hole
                maskInverted: true
                maskThresholdMin: 0.5
                maskSpreadAtMin: 0.5
            }

            // Ring on the edge, fading in as it leaves the origin and out near the end
            Rectangle {
                visible: root.phase === "reveal"
                x: win.cx - width / 2
                y: win.cy - height / 2
                width: win.radius * 2 + root.ringWidth
                height: width
                radius: width / 2
                color: "transparent"
                border.width: root.ringWidth
                border.color: Qt.tint(root.ring1, Qt.rgba(root.ring2.r, root.ring2.g, root.ring2.b, root.progress))
                opacity: Math.min(1, root.progress * 8, (1 - root.progress) * 4)
            }
        }
    }
}
