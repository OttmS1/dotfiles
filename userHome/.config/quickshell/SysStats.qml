pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// CPU, RAM and GPU load, polled every Theme.sysInterval ms.
//
// GPU is the NVIDIA dGPU. nvidia-smi wakes it from runtime sleep (and costs
// battery), so it's only queried while the card is already awake; otherwise
// gpu is -1 ("sleep").
Singleton {
    id: root

    property real cpu: 0            // 0..1
    property real ram: 0            // 0..1
    property real ramUsedGiB: 0
    property real ramTotalGiB: 0
    property real gpu: -1           // 0..1, or -1 while the GPU sleeps
    property int gpuTemp: 0         // °C

    readonly property string gpuPowerFile: "/sys/bus/pci/devices/0000:01:00.0/power/runtime_status"

    // "off", "good", "warn" or "crit" for a 0..1 load (-1 = off)
    function status(load: real): string {
        return load < 0             ? "off"
             : load < Theme.sysWarn ? "good"
             : load < Theme.sysCrit ? "warn"
             :                        "crit"
    }

    function color(load: real): color {
        return { off: Theme.muted, good: Theme.good, warn: Theme.warn, crit: Theme.crit }[status(load)]
    }

    // Highest of the three, for the closed tab's icon
    readonly property real worst: Math.max(cpu, ram, gpu)

    property var prevCpu: null

    Timer {
        interval: Theme.sysInterval
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            stat.reload()
            meminfo.reload()
            gpuPower.reload()
        }
    }

    // CPU: share of non-idle time since the last poll
    FileView {
        id: stat
        path: "/proc/stat"
        onLoaded: {
            const f = text().split("\n")[0].trim().split(/\s+/).slice(1).map(Number)
            const idle = f[3] + f[4]   // idle + iowait
            const total = f.reduce((a, b) => a + b, 0)
            if (root.prevCpu) {
                const dt = total - root.prevCpu.total
                root.cpu = dt > 0 ? 1 - (idle - root.prevCpu.idle) / dt : 0
            }
            root.prevCpu = { total, idle }
        }
    }

    // RAM: everything not available for new allocations
    FileView {
        id: meminfo
        path: "/proc/meminfo"
        onLoaded: {
            const m = {}
            for (const line of text().split("\n")) {
                const [key, value] = line.split(":")
                if (value) m[key] = parseInt(value)   // kB
            }
            root.ramTotalGiB = m.MemTotal / 1048576
            root.ramUsedGiB = (m.MemTotal - m.MemAvailable) / 1048576
            root.ram = 1 - m.MemAvailable / m.MemTotal
        }
    }

    // GPU: only ask nvidia-smi if the card is already awake
    FileView {
        id: gpuPower
        path: root.gpuPowerFile
        onLoaded: {
            if (text().trim() === "active") {
                if (!smi.running) smi.running = true
            } else {
                root.gpu = -1
            }
        }
        onLoadFailed: root.gpu = -1
    }

    Process {
        id: smi
        command: ["nvidia-smi", "--query-gpu=utilization.gpu,temperature.gpu", "--format=csv,noheader,nounits"]
        stdout: StdioCollector {
            onStreamFinished: {
                const [util, temp] = text.split(",").map(s => parseInt(s))
                if (isNaN(util)) return
                root.gpu = util / 100
                root.gpuTemp = temp
            }
        }
    }
}
