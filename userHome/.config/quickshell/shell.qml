import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Bluetooth
import QtQuick
import QtQuick.Shapes

// Vertical bar on the left edge, styled after the nvim lualine bar. A narrow
// strip (Theme.barReserve) is reserved; tabs ("pods", see Pod.qml) swell out of
// it over the windows when their focus space is open (SUPER + N, then a letter):
//   - workspaces at the top: circles, accent circle = focused
//   - system monitor (M): chip icon tinted by the busiest of CPU/RAM/GPU;
//     open = a meter for each, tinted by its own load (SysStats.qml), plus
//     battery level and time left (Battery.qml)
//   - volume (V): speaker icon for the master level; open = mixer (Mixer.qml)
//   - clock (C): clock icon; open = full time and date
//   - Spotify (S): Spotify icon, accent while playing; open = now playing + controls
//     (SpotifyPanel.qml)
//   - Bluetooth (B): Bluetooth icon, accent while a device is connected; open = remembered
//     devices with keyboard controls (BluetoothPanel.qml)
//   - Wi-Fi (I): signal of the connected network; open = networks with keyboard
//     controls (WifiPanel.qml, Wifi.qml)
//   - themeux (W): a divot opens in the middle of the strip, which tapers down to a
//     thin band there, like the strip's ends; then a rounded window slides out of it
//     with themeux's themes by wallpaper (ThemePicker.qml)
// Only the pods take mouse input. Colors come from Theme.qml (filled in by themeux).
ShellRoot {
    // Keybind API: the focus keys (SUPER + N, then a letter) call in here. See Focus.qml.
    IpcHandler {
        target: "focus"

        function cycle(): void { Focus.cycle() }
        function toggle(space: string): void { Focus.toggle(space) }
        function open(space: string): void { Focus.open(space) }
        function close(): void { Focus.close() }
        function current(): string { return Focus.space }
        function pin(): void { Focus.pin() }
    }

    // The theme-change transition runs as its own qs instance (transition/shell.qml) so it
    // outlives the restart `themeux apply` does. Tell it this bar is up (it reveals the new
    // theme then), or start it if it isn't running. PassThrough: draw at the monitor's real
    // scale (1.5) rather than Qt's rounded 2, so the frozen screenshot stays pixel-exact.
    Process {
        running: true
        command: ["sh", "-c", `
            qs -p "$1" ipc call transition ready "$2" "$3" >/dev/null 2>&1 ||
                QT_SCALE_FACTOR_ROUNDING_POLICY=PassThrough setsid -f qs -p "$1" -d >/dev/null 2>&1`,
            "sh", `${Quickshell.env("HOME")}/.config/quickshell/transition`,
            String(Theme.border1), String(Theme.border2)]
    }

    SystemClock {
        id: clock
        precision: Focus.space === "clock" ? SystemClock.Seconds : SystemClock.Minutes
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: panel
            required property var modelData
            screen: modelData

            // The monitor's real scale (e.g. 1.5). Qt rounds it up to 2 for this surface and
            // Hyprland scales the result down, so lines only stay crisp when placed and
            // sized on whole screen pixels: snap() rounds logical px to those.
            readonly property real pxScale: Hyprland.monitorFor(modelData)?.scale || 1   // 0 until Hyprland reports it
            function snap(v: real): real {
                return Math.round(v * pxScale) / pxScale
            }

            anchors { top: true; bottom: true; left: true }
            // Wide enough for the widest open tab; the empty part is transparent
            // and click-through (see mask), so it costs nothing.
            implicitWidth: Math.max(Theme.barWidth + 2 * Theme.barMargin,
                                    ...outline.pods.map(p => p.x + p.openWidth + Theme.barMargin))
            // Pinned, the strip is reserved like a normal bar; otherwise the bar only
            // pops up briefly, so it overlays windows instead of pushing them around
            exclusiveZone: Focus.pinned ? Theme.barReserve : 0
            color: "transparent"

            // Clicks outside the pods pass through to the windows below
            mask: Region {
                item: capsule
                Region { item: sysPod }
                Region { item: volumePod }
                Region { item: clockPod }
                Region { item: spotifyPod }
                Region { item: bluetoothPod }
                Region { item: wifiPod }
                Region { item: themeuxWindow }
            }

            // The mixer, the Spotify controls and the Bluetooth and Wi-Fi lists take the keyboard while open, on the focused monitor only
            readonly property bool focusedScreen: Hyprland.focusedMonitor?.name === modelData.name
            WlrLayershell.keyboardFocus: (volumePod.open || spotifyPod.open || bluetoothPod.open || wifiPod.open || themeuxSplit.open) && focusedScreen
                                         ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            // Everything slides in from the left edge while the leader key (SUPER + N)
            // is held in its submap or a space is open, and back out otherwise.
            Item {
                id: slider
                width: panel.width
                height: panel.height
                // Starts hidden; the animations below move it (not bindings, so the
                // in and out animations can each have their own timing). Set once, not
                // bound: a binding to panel.width would re-run whenever the panel resizes
                // and throw the bar off screen while it's showing.
                opacity: 0
                Component.onCompleted: x = -panel.width

                // Slides in quickly; slides out slower and softer, fading as it goes
                ParallelAnimation {
                    id: showAnim
                    NumberAnimation { target: slider; property: "x"; to: 0; duration: 180; easing.type: Easing.OutQuint }
                    NumberAnimation { target: slider; property: "opacity"; to: 1; duration: 120; easing.type: Easing.InOutSine }
                }
                ParallelAnimation {
                    id: hideAnim
                    NumberAnimation { target: slider; property: "x"; to: -panel.width; duration: 550; easing.type: Easing.InOutSine }
                    NumberAnimation { target: slider; property: "opacity"; to: 0; duration: 550; easing.type: Easing.InOutSine }
                }
                Connections {
                    target: Focus
                    function onShownChanged() {
                        if (Focus.shown) { hideAnim.stop(); showAnim.restart() }
                        else { showAnim.stop(); hideAnim.restart() }
                    }
                }

                // The strip and its pods as one solid shape. Its right edge is made of
                // cubic S-curves (x³ turned on its side: vertical at both ends, flat
                // through the middle): the strip tapers to nothing at the top and
                // bottom of the screen, and swells out to wrap each pod.
                Shape {
                    id: blob
                    anchors.fill: parent
                    preferredRendererType: Shape.CurveRenderer

                    ShapePath {
                        id: outline
                        // Pods the outline wraps, top to bottom. The workspaces have no bulge;
                        // tabs only bulge while open (closed, they sit flush with the strip).
                        readonly property list<Item> pods: [themeuxSplit, termSplit, wifiPod, bluetoothPod, spotifyPod, sysPod, volumePod, clockPod]
                        readonly property real r: Theme.barReserve              // strip edge
                        readonly property real t: Theme.stripTaper
                        readonly property real f: Theme.podFlare
                        readonly property real h: blob.height

                        fillColor: Theme.surface
                        strokeColor: "transparent"

                        // S-curve from (a, y0) to (b, y0 + len): control points pull the
                        // ends vertical and leave the middle horizontal.
                        function s(a, b, y0, len) {
                            return `C ${a} ${y0 + len} ${b} ${y0} ${b} ${y0 + len}`
                        }

                        // The outline as an SVG path (also stroked, see the outline below)
                        readonly property string svg: {
                            const p = outline
                            const parts = [`M 0 0`, p.s(0, p.r, 0, p.t)]     // top taper
                            // Divots that are open or still closing. Two at once (switching
                            // straight between themeux and the terminal) overlap in the middle:
                            // draw them as one, spanning both, open as far as either.
                            let list = p.pods.filter(pod => !pod.divot || pod.p > 0 || pod.merged)
                            const divots = list.filter(pod => pod.divot)
                            if (divots.length > 1) {
                                const top = Math.min(...divots.map(d => d.y))
                                const bot = Math.max(...divots.map(d => d.y + d.height))
                                const m = divots.find(d => d.merged)
                                list = list.filter(pod => !pod.divot).concat([{
                                    divot: true, y: top, height: bot - top, taper: divots[0].taper,
                                    inner: Math.min(...divots.map(d => d.inner)),
                                    p: Math.max(...divots.map(d => d.p)),
                                    merged: !!m, over: m ? m.over : 0, windowRight: m ? m.windowRight : 0,
                                }])
                            }
                            // Top to bottom (the divot sits in the middle, wherever the tabs are)
                            for (const pod of list.sort((a, b) => a.y - b.y)) {
                                // The divot: the strip tapers in to a thin band above the gap and
                                // back out below it, with the same curve as its top and bottom ends
                                if (pod.divot) {
                                    const top = pod.y, bot = pod.y + pod.height, t = pod.taper
                                    const band = pod.inner
                                    if (pod.p <= 0 && !pod.merged) continue
                                    parts.push(`L ${p.r} ${top - t}`,
                                               p.s(p.r, band, top - t, t))
                                    // Closing, the strip's edge sweeps back over the window while it
                                    // is still sliding in: wrap the window into the outline, with
                                    // fillets at the joins that grow as the edge passes its clip line
                                    if (pod.merged) {
                                        const w = themeuxWindow
                                        const wTop = w.y, wBot = w.y + w.height, xr = pod.windowRight
                                        const room = Math.max(0, (xr - band) / 2)
                                        const fy = Math.min(Theme.themeuxWindowGap, pod.over)   // fits in the gap above/below
                                        const fx = Math.min(fy, room)
                                        const rx = Math.min(Theme.themeuxWindowRadius, room)
                                        const ry = Math.min(Theme.themeuxWindowRadius, (wBot - wTop) / 2)
                                        const k = 0.45
                                        parts.push(`L ${band} ${wTop - fy}`,
                                                   `C ${band} ${wTop - fy * k} ${band + fx * k} ${wTop} ${band + fx} ${wTop}`,
                                                   `L ${xr - rx} ${wTop}`,
                                                   `A ${rx} ${ry} 0 0 1 ${xr} ${wTop + ry}`,
                                                   `L ${xr} ${wBot - ry}`,
                                                   `A ${rx} ${ry} 0 0 1 ${xr - rx} ${wBot}`,
                                                   `L ${band + fx} ${wBot}`,
                                                   `C ${band + fx * k} ${wBot} ${band} ${wBot + fy * k} ${band} ${wBot + fy}`)
                                    }
                                    parts.push(`L ${band} ${bot}`,
                                               p.s(band, p.r, bot, t))
                                    continue
                                }
                                const x = pod.x + pod.width, top = pod.y, bot = pod.y + pod.height
                                const f = pod.flare ?? p.f                    // pods may set their own flare
                                const rad = pod.radius ?? 0
                                if (rad <= 0) {
                                    parts.push(`L ${p.r} ${top - f}`,
                                               p.s(p.r, x, top - f, f),      // flare out
                                               `L ${x} ${bot}`,
                                               p.s(x, p.r, bot, f))          // flare back in
                                    continue
                                }
                                // Rounded pod: half an S-curve turns out of the strip into a
                                // flat top, then rounded corners on the far end. Everything is
                                // clamped by the pod's width, so it folds flat into the strip
                                // as the pod shrinks to nothing.
                                const room = Math.max(0, (x - p.r) / 2)
                                const fx = Math.min(f, room)
                                const rx = Math.min(rad, room), ry = Math.min(rad, (bot - top) / 2)
                                const k = 0.45   // control-point pull for the half S-curves
                                parts.push(`L ${p.r} ${top - f}`,
                                           `C ${p.r} ${top - f * k} ${p.r + fx * k} ${top} ${p.r + fx} ${top}`,
                                           `L ${x - rx} ${top}`,
                                           `A ${rx} ${ry} 0 0 1 ${x} ${top + ry}`,
                                           `L ${x} ${bot - ry}`,
                                           `A ${rx} ${ry} 0 0 1 ${x - rx} ${bot}`,
                                           `L ${p.r + fx} ${bot}`,
                                           `C ${p.r + fx * k} ${bot} ${p.r} ${bot + f * k} ${p.r} ${bot + f}`)
                            }
                            parts.push(`L ${p.r} ${p.h - p.t}`,
                                       p.s(p.r, 0, p.h - p.t, p.t),          // bottom taper
                                       `Z`)
                            return parts.join(" ")
                        }

                        PathSvg { path: outline.svg }
                    }
                }

                // The bar's outline, in Hyprland's active border colors. Open at the
                // left (no Z): that side is the screen edge.
                GradientStroke {
                    anchors.fill: parent
                    pixelScale: panel.pxScale
                    path: outline.svg.replace(/\s*Z\s*$/, "")
                }

                // ── Workspaces (top) ───────────────────────────────────────────
                Item {
                    id: capsule
                    x: Theme.columnX   // centers the circles in the strip
                    y: Theme.stripTaper   // starts where the strip reaches full width
                    width: Theme.barWidth
                    height: pills.implicitHeight + 2 * Theme.capsulePad

                    Behavior on height { NumberAnimation { duration: 150; easing.type: Easing.OutQuint } }

                    Column {
                        id: pills
                        anchors.centerIn: parent
                        spacing: 2

                        Repeater {
                            // Normal workspaces only (special ones have negative ids)
                            model: Hyprland.workspaces.values.filter(w => w.id > 0)

                            Rectangle {
                                required property HyprlandWorkspace modelData
                                readonly property bool active: Hyprland.focusedWorkspace === modelData

                                anchors.horizontalCenter: parent.horizontalCenter
                                width: Theme.wsSize
                                height: Theme.wsSize
                                radius: width / 2     // circle highlight
                                color: active ? Theme.accent : "transparent"

                                Behavior on color { ColorAnimation { duration: 150 } }

                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.name
                                    color: active ? Theme.accentFg
                                         : modelData.urgent ? Theme.urgent : Theme.fg
                                    font { family: Theme.font; pixelSize: Theme.fontSize; bold: active }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: modelData.activate()
                                }
                            }
                        }
                    }
                }

                // ── themeux (SUPER + N, W) ──────────────────────────────────
                // A divot in the middle of the strip, down to a thin band (Theme.themeuxBand).
                // `p` runs 0..1: the divot keeps its full length and the strip's edge in it
                // moves left to the band (and back right when closing), so at 0 the strip is whole. Only the outline draws it (see `divot` above).
                Item {
                    id: themeuxSplit
                    readonly property bool open: Focus.space === "themeux"
                    readonly property bool divot: true   // read by the outline
                    // Opening: the divot opens (p), then the window slides out (slide).
                    // Closing: the window slides back in, then the divot closes.
                    property real p: open ? 1 : 0
                    Behavior on p {
                        SequentialAnimation {
                            // Closing: starts as far before the slide ends as the slide started into it opening
                            PauseAnimation {
                                duration: themeuxSplit.open ? 0
                                        : Math.max(0, Theme.themeuxSlideMs - (1 - Theme.themeuxSlideAt) * Theme.themeuxDivotMs)
                            }
                            NumberAnimation {
                                duration: Theme.themeuxDivotMs
                                easing.type: Easing.InOutQuint
                            }
                        }
                    }
                    property real slide: open ? 1 : 0
                    Behavior on slide {
                        SequentialAnimation {
                            PauseAnimation { duration: themeuxSplit.open ? Theme.themeuxSlideAt * Theme.themeuxDivotMs : 0 }
                            NumberAnimation {
                                duration: Theme.themeuxSlideMs
                                easing.type: themeuxSplit.open ? Easing.OutCubic : Easing.InCubic
                            }
                        }
                    }

                    readonly property real taper: Theme.stripTaper
                    // x of the strip's edge inside the divot: the strip edge at 0, the band at 1
                    readonly property real inner: Theme.barReserve * (1 - (1 - Theme.themeuxBand) * p)
                    // Room for the window, reserved up front like the tabs' open widths
                    // (the panel doesn't resize mid-animation)
                    readonly property real openWidth: themeuxWindow.baseX + Theme.themeuxWindowWidth
                    // Right edge of the visible window, and how far the strip's edge has passed
                    // the window's clip line. Past it, while the window is still out, the
                    // outline wraps the window (`merged`, see the divot above).
                    readonly property real windowRight: themeuxWindow.baseX + Theme.themeuxWindowWidth * slide
                    readonly property real over: inner - themeuxWindow.baseX
                    readonly property bool merged: over > 0 && slide > 0 && windowRight > inner

                    x: 0
                    width: Theme.barReserve
                    height: Theme.themeuxGap
                    y: (panel.height - height) / 2
                }

                // ── Temporary terminal (SUPER + N, T) ─────────────────────────
                // A taller divot like themeux's; a real Alacritty window (Term.qml) slides out
                // of it, placed by Hyprland rules: Theme.themeuxWindowGap clear of the band
                // and the strip's ends, like the themeux window. Closing kills the terminal.
                // Only on the focused monitor, so only one terminal is launched.
                Item {
                    id: termSplit
                    readonly property bool open: Focus.space === "terminal" && panel.focusedScreen
                    readonly property bool divot: true   // read by the outline
                    readonly property bool merged: false // the window is Hyprland's, not drawn here
                    property real p: open ? 1 : 0
                    Behavior on p {
                        SequentialAnimation {
                            // Closing: the window slides back in first (Hyprland's animation)
                            PauseAnimation {
                                duration: termSplit.open ? 0
                                        : Math.max(0, Theme.themeuxSlideMs - (1 - Theme.themeuxSlideAt) * Theme.themeuxDivotMs)
                            }
                            NumberAnimation {
                                duration: Theme.themeuxDivotMs
                                easing.type: Easing.InOutQuint
                            }
                        }
                    }
                    readonly property real taper: Theme.stripTaper
                    readonly property real inner: Theme.barReserve * (1 - (1 - Theme.themeuxBand) * p)
                    readonly property real openWidth: Theme.barReserve   // nothing of the bar's sticks out

                    x: 0
                    width: Theme.barReserve
                    height: Theme.termGap
                    y: (panel.height - height) / 2

                    // Opening: launch the window as far into the divot opening as the themeux
                    // window starts sliding. Closing: kill it straight away.
                    onOpenChanged: {
                        if (open) spawnDelay.restart()
                        else { spawnDelay.stop(); Term.close() }
                    }
                    Timer {
                        id: spawnDelay
                        interval: Theme.themeuxSlideAt * Theme.themeuxDivotMs
                        onTriggered: Term.spawn(
                            panel.snap(Theme.barReserve * Theme.themeuxBand + Theme.themeuxWindowGap),
                            panel.snap(termSplit.y + Theme.themeuxWindowGap),
                            Theme.termWindowWidth,
                            Theme.termGap - 2 * Theme.themeuxWindowGap,
                            Theme.themeuxWindowRadius,
                            Theme.outlineWidth)
                    }
                }

                // The window in the divot: Theme.themeuxWindowGap clear of the band and of
                // the strip's ends above and below. It slides out from behind a line just
                // past the band (the clip), so it seems to come out of the gap.
                Item {
                    id: themeuxWindow
                    // Placed on whole screen pixels (panel.snap), so its outline is even on every side
                    readonly property real baseX: panel.snap(Theme.barReserve * Theme.themeuxBand + Theme.themeuxWindowGap)
                    // The clip line follows the strip's edge once it passes, so the window's
                    // contents never draw over the strip
                    x: Math.max(baseX, panel.snap(themeuxSplit.inner))
                    width: themeuxSplit.slide > 0 ? panel.snap(Theme.themeuxWindowWidth) : 0   // nothing to click while in
                    height: panel.snap(Theme.themeuxGap - 2 * Theme.themeuxWindowGap)
                    y: panel.snap((panel.height - height) / 2)
                    clip: true

                    Rectangle {
                        width: panel.snap(Theme.themeuxWindowWidth)
                        height: parent.height
                        x: themeuxWindow.baseX - themeuxWindow.x - width * (1 - themeuxSplit.slide)
                        radius: Theme.themeuxWindowRadius
                        color: Theme.surface

                        // Themes by wallpaper; takes the keyboard while open (ThemePicker.qml)
                        ThemePicker {
                            anchors { fill: parent; margins: Theme.themeuxPad }
                            open: themeuxSplit.open
                            screen: panel.modelData
                        }

                        // Outline, along the inside of its edge. Hidden while the bar's
                        // outline wraps the window (themeuxSplit.merged).
                        GradientStroke {
                            visible: !themeuxSplit.merged
                            anchors.fill: parent
                            radius: Theme.themeuxWindowRadius
                            pixelScale: panel.pxScale
                        }
                    }
                }

                // ── Tabs (bottom, stacked upward) ────────────────────────────
                // Clock: an icon; SUPER + N, C shows the full time and date
                Pod {
                    id: clockPod
                    open: Focus.space === "clock"
                    icon: String.fromCodePoint(0xF017)   // nf-fa-clock
                    y: panel.height - Theme.podBottom - height
                    onIconClicked: Focus.toggle("clock")

                    Text {
                        height: Theme.podHeight
                        verticalAlignment: Text.AlignVCenter
                        text: Qt.formatDateTime(clock.date, "hh:mm:ss  ddd MMM d yyyy")
                        color: Theme.fg
                        font { family: Theme.font; pixelSize: Theme.podFontSize }
                    }
                }

                // Volume: a speaker showing the master level (muted / low / medium /
                // loud); SUPER + N, V opens the mixer, which takes the keyboard
                Pod {
                    id: volumePod
                    open: Focus.space === "volume"
                    icon: Audio.icon
                    iconSize: Theme.volumeIconSize
                    iconColor: open ? Theme.accent : Audio.muted ? Theme.muted : Theme.fg
                    y: clockPod.y - Theme.podSpacing - height
                    onIconClicked: Focus.toggle("volume")
                    onOpenChanged: if (open) mixer.forceActiveFocus()

                    Mixer { id: mixer }
                }

                // System monitor: a chip tinted by the busiest of CPU/RAM/GPU;
                // SUPER + N, M opens a meter for each, tinted by its own load
                Pod {
                    id: sysPod
                    open: Focus.space === "sysmon"
                    icon: String.fromCodePoint(0xF2DB)   // nf-fa-microchip
                    iconColor: SysStats.color(SysStats.worst)
                    y: volumePod.y - Theme.podSpacing - height
                    onIconClicked: Focus.toggle("sysmon")

                    Column {
                        Meter {
                            label: "CPU"
                            value: SysStats.cpu
                            valueText: `${Math.round(SysStats.cpu * 100)}%`
                            tint: SysStats.color(SysStats.cpu)
                        }
                        Meter {
                            label: "RAM"
                            value: SysStats.ram
                            valueText: `${SysStats.ramUsedGiB.toFixed(1)}/${Math.round(SysStats.ramTotalGiB)}G`
                            tint: SysStats.color(SysStats.ram)
                        }
                        Meter {
                            label: "GPU"
                            value: Math.max(0, SysStats.gpu)
                            valueText: SysStats.gpu < 0 ? "sleep" : `${Math.round(SysStats.gpu * 100)}% ${SysStats.gpuTemp}°`
                            tint: SysStats.color(SysStats.gpu)
                        }
                        // Hidden on machines without a battery (Battery.qml)
                        Meter {
                            visible: Battery.present
                            label: "BAT"
                            value: Battery.level
                            valueText: Battery.text
                            tint: Battery.color
                        }
                    }
                }

                // Spotify: accent while playing, muted when spotify_player isn't running;
                // SUPER + N, S opens now playing with keyboard controls
                Pod {
                    id: spotifyPod
                    open: Focus.space === "spotify"
                    icon: String.fromCodePoint(0xF1BC)   // nf-fa-spotify
                    iconColor: open || Spotify.playing ? Theme.accent : Spotify.running ? Theme.fg : Theme.muted
                    y: sysPod.y - Theme.podSpacing - height
                    onIconClicked: Focus.toggle("spotify")
                    onOpenChanged: {
                        Spotify.tracking = open
                        if (open) spotifyPanel.forceActiveFocus()
                    }

                    SpotifyPanel { id: spotifyPanel; pxScale: panel.pxScale }
                }

                // Bluetooth: accent while a device is connected, muted when the adapter
                // is off; SUPER + N, B lists remembered devices with keyboard controls
                Pod {
                    id: bluetoothPod
                    readonly property bool powered: Bluetooth.defaultAdapter?.enabled ?? false
                    readonly property bool anyConnected: Bluetooth.devices.values.some(d => d.connected)
                    open: Focus.space === "bluetooth"
                    icon: String.fromCodePoint(0xF293)   // nf-fa-bluetooth
                    iconColor: open || anyConnected ? Theme.accent : powered ? Theme.fg : Theme.muted
                    y: spotifyPod.y - Theme.podSpacing - height
                    onIconClicked: Focus.toggle("bluetooth")
                    onOpenChanged: if (open) bluetoothPanel.forceActiveFocus()

                    BluetoothPanel { id: bluetoothPanel }
                }

                // Wi-Fi (iwd): signal of the connected network, muted when disconnected
                // or off; SUPER + N, I lists networks with keyboard controls
                Pod {
                    id: wifiPod
                    open: Focus.space === "wifi"
                    icon: Wifi.icon
                    iconColor: open ? Theme.accent : Wifi.current ? Theme.fg : Theme.muted
                    y: bluetoothPod.y - Theme.podSpacing - height
                    onIconClicked: Focus.toggle("wifi")
                    onOpenChanged: {
                        Wifi.tracking = open
                        if (open) wifiPanel.forceActiveFocus()
                    }

                    WifiPanel { id: wifiPanel; open: wifiPod.open }
                }
            }
        }
    }
}
