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
            }

            // The mixer, the Spotify controls and the Bluetooth list take the keyboard while open, on the focused monitor only
            readonly property bool focusedScreen: Hyprland.focusedMonitor?.name === modelData.name
            WlrLayershell.keyboardFocus: (volumePod.open || spotifyPod.open || bluetoothPod.open) && focusedScreen
                                         ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            // Everything slides in from the left edge while the leader key (SUPER + N)
            // is held in its submap or a space is open, and back out otherwise.
            Item {
                id: slider
                width: panel.width
                height: panel.height
                // Starts hidden; the animations below move it (not bindings, so the
                // in and out animations can each have their own timing)
                x: -panel.width
                opacity: 0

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
                        readonly property list<Item> pods: [bluetoothPod, spotifyPod, sysPod, volumePod, clockPod]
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

                        PathSvg {
                            path: {
                                const p = outline
                                const parts = [`M 0 0`, p.s(0, p.r, 0, p.t)]     // top taper
                                for (const pod of p.pods) {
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
                        }
                    }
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

                    SpotifyPanel { id: spotifyPanel }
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
            }
        }
    }
}
