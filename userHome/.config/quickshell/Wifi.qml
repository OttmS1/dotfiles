pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Wi-Fi as seen by iwd, over D-Bus (busctl). Quickshell's own Networking module only
// talks to NetworkManager, and this machine runs iwd + systemd-networkd.
// Writes (connect, disconnect, forget, power) need the iwd D-Bus policy to allow the
// user: the stock policy allows the wheel and network groups.
//
// `networks` holds, in display order:
//   the connected network, saved networks in range, other networks in range
//   (strongest first), then saved networks out of range.
// Each entry: { id, name, type ("psk" | "open" | "8021x" | ...), connected, known,
//               inRange, dbm, netPath, knownPath }
Singleton {
    id: root

    // Set while the Wi-Fi tab is open: polls faster
    property bool tracking: false

    property bool available: false      // iwd answered and has a station-mode device
    property bool powered: false
    property string devicePath: ""      // e.g. /net/connman/iwd/0/6
    property string deviceName: ""      // e.g. wlan0
    property string stationState: ""    // connected / connecting / disconnecting / disconnected / roaming
    property bool scanning: false
    property var networks: []

    readonly property var current: networks.find(n => n.connected) ?? null

    // Id of the network a connect is running for, and the last action's error
    property string pending: ""
    property string error: ""
    readonly property bool busy: action.running

    // Signal bars, 1..4 (iwctl's thresholds)
    function bars(dbm: real): int {
        return dbm >= -60 ? 4 : dbm >= -67 ? 3 : dbm >= -75 ? 2 : 1
    }
    function barsIcon(dbm: real): string {
        return String.fromCodePoint([0xF091F, 0xF0922, 0xF0925, 0xF0928][bars(dbm) - 1])  // nf-md-wifi_strength_1..4
    }

    // Bar icon: signal of the connected network, an outline when disconnected,
    // crossed out when Wi-Fi is off or iwd isn't there
    readonly property string icon: !available ? String.fromCodePoint(0xF092E)   // nf-md-wifi_strength_off_outline
                                 : !powered   ? String.fromCodePoint(0xF092D)   // nf-md-wifi_strength_off
                                 : current    ? barsIcon(current.dbm)
                                 :              String.fromCodePoint(0xF092F)   // nf-md-wifi_strength_outline

    // ── Actions ───────────────────────────────────────────────────────────
    function connect(n): void {
        if (!n) return
        if (!n.inRange) { error = `${n.name} is out of range`; return }
        if (n.connected) return
        if (n.known || n.type === "open")
            run(["busctl", "--system", "call", "net.connman.iwd", n.netPath, "net.connman.iwd.Network", "Connect"], n.id)
        else if (n.type === "psk")
            error = "Needs a password"   // the panel asks for one and calls connectWithPassphrase
        else
            error = `${n.type} network: set it up with iwctl`
    }
    // The passphrase goes to iwctl as an argument (no shell); iwd saves it on success
    function connectWithPassphrase(n, passphrase: string): void {
        if (!n || passphrase === "") return
        run(["iwctl", "--passphrase", passphrase, "station", deviceName, "connect", n.name], n.id)
    }
    function disconnect(n): void {
        if (n?.connected)
            run(["busctl", "--system", "call", "net.connman.iwd", devicePath, "net.connman.iwd.Station", "Disconnect"])
    }
    function forget(n): void {
        if (n?.known)
            run(["busctl", "--system", "call", "net.connman.iwd", n.knownPath, "net.connman.iwd.KnownNetwork", "Forget"])
    }
    function togglePower(): void {
        if (devicePath)
            run(["busctl", "--system", "set-property", "net.connman.iwd", devicePath,
                 "net.connman.iwd.Device", "Powered", "b", powered ? "false" : "true"])
    }
    function scan(): void {
        if (powered && devicePath && !scanProc.running) {
            scanProc.command = ["busctl", "--system", "call", "net.connman.iwd", devicePath, "net.connman.iwd.Station", "Scan"]
            scanProc.running = true
        }
    }
    function needsPassphrase(n): bool {
        return n && n.inRange && !n.known && !n.connected && n.type === "psk"
    }

    function run(cmd, pendingId): void {
        if (action.running) return
        error = ""
        pending = pendingId ?? ""
        // Wrapped so stderr and the exit code arrive together on stdout
        action.command = ["sh", "-c", '"$@" 2>&1; echo "exit:$?"', "sh", ...cmd]
        action.running = true
    }

    Process {
        id: action
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = text.replace(/\x1b\[[0-9;]*m/g, "").split("\n").map(l => l.trim()).filter(l => l)
                const code = Number((lines.pop() ?? "exit:1").slice(5))
                if (code !== 0) {
                    const msg = (lines.pop() ?? "Failed").replace(/^Call failed:\s*/, "")
                    root.error = msg.length > 60 ? msg.slice(0, 57) + "…" : msg
                }
                root.pending = ""
                root.refresh()
            }
        }
    }

    Process { id: scanProc }

    // ── State ─────────────────────────────────────────────────────────────
    function refresh(): void {
        if (poll.running) return
        // $1: the station to ask for signal levels (known after the first poll)
        poll.command = ["sh", "-c",
            'busctl --system --json=short call net.connman.iwd / org.freedesktop.DBus.ObjectManager GetManagedObjects || exit; ' +
            'echo; [ -n "$1" ] && busctl --system --json=short call net.connman.iwd "$1" net.connman.iwd.Station GetOrderedNetworks',
            "sh", root.powered ? root.devicePath : ""]
        poll.running = true
    }

    Process {
        id: poll
        stdout: StdioCollector { onStreamFinished: root.parse(text) }
    }

    Timer { id: again; interval: 300; onTriggered: root.refresh() }

    Timer {
        running: true
        repeat: true
        triggeredOnStart: true
        interval: root.tracking ? 2000 : 10000
        onTriggered: root.refresh()
    }

    onTrackingChanged: if (tracking) { error = ""; scan(); refresh() }

    function parse(text: string): void {
        const lines = text.split("\n").filter(l => l.trim())
        let objs
        try { objs = JSON.parse(lines[0]).data[0] } catch (e) { available = false; networks = []; return }
        const dbm = {}
        try { for (const [p, s] of JSON.parse(lines[1]).data[0]) dbm[p] = s / 100 } catch (e) {}
        const val = (ifs, iface, key) => ifs[`net.connman.iwd.${iface}`]?.[key]?.data

        // The station-mode device (its Station interface goes away while powered off)
        let dev = ""
        for (const [path, ifs] of Object.entries(objs))
            if (val(ifs, "Device", "Mode") === "station") { dev = path; break }
        const hadDevice = devicePath !== "" && powered
        available = dev !== ""
        devicePath = dev
        if (!dev) { networks = []; return }
        const d = objs[dev]
        deviceName = val(d, "Device", "Name") ?? ""
        powered = val(d, "Device", "Powered") ?? false
        stationState = val(d, "Station", "State") ?? ""
        scanning = val(d, "Station", "Scanning") ?? false

        const byId = {}
        for (const [path, ifs] of Object.entries(objs)) {
            const id = path.split("/").pop()
            if (ifs["net.connman.iwd.Network"] && val(ifs, "Network", "Device") === dev) {
                byId[id] = Object.assign(byId[id] ?? {}, {
                    id, netPath: path,
                    name: val(ifs, "Network", "Name"),
                    type: val(ifs, "Network", "Type"),
                    connected: val(ifs, "Network", "Connected") ?? false,
                    inRange: true,
                    dbm: dbm[path] ?? -100,
                })
            } else if (ifs["net.connman.iwd.KnownNetwork"]) {
                const n = byId[id] ?? { id, name: val(ifs, "KnownNetwork", "Name"), type: val(ifs, "KnownNetwork", "Type"),
                                        connected: false, inRange: false, dbm: -100, netPath: "" }
                byId[id] = Object.assign(n, { known: true, knownPath: path })
            }
        }
        const rank = n => n.connected ? 0 : n.inRange && n.known ? 1 : n.inRange ? 2 : 3
        networks = Object.values(byId)
            .map(n => Object.assign({ known: false, knownPath: "" }, n))
            .sort((a, b) => rank(a) - rank(b) || b.dbm - a.dbm || a.name.localeCompare(b.name))

        // First poll after finding the device (or powering on): ask again for signal levels
        if (!hadDevice && powered) again.restart()
    }
}
