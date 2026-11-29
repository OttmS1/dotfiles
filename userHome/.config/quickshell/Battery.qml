pragma Singleton

import Quickshell
import Quickshell.Services.UPower
import QtQuick

// Laptop battery from UPower (the combined "display device", like upower's
// DisplayDevice). `present` is false on machines without a battery, so the
// meter can hide itself.
Singleton {
    id: root

    readonly property UPowerDevice device: UPower.displayDevice
    readonly property bool present: (device?.ready ?? false) && device.isPresent && device.isLaptopBattery

    readonly property real level: device?.percentage ?? 0   // 0..1
    readonly property bool charging: device?.state === UPowerDeviceState.Charging
    readonly property bool full: device?.state === UPowerDeviceState.FullyCharged
    // Seconds; 0 while UPower is still estimating
    readonly property real timeLeft: charging ? (device?.timeToFull ?? 0) : (device?.timeToEmpty ?? 0)

    // "85%  3:12" on battery, "85% +1:05" while charging (time to full), "full" when done
    readonly property string text: {
        if (full) return "full"
        const pct = `${Math.round(level * 100)}%`
        if (timeLeft <= 0) return charging ? `${pct} +` : pct
        const m = Math.round(timeLeft / 60)
        const time = `${Math.floor(m / 60)}:${String(m % 60).padStart(2, "0")}`
        return charging ? `${pct} +${time}` : `${pct}  ${time}`
    }

    // Low is bad: good above Theme.batWarn, warn down to Theme.batCrit, then crit.
    // Charging (or full) always counts as good.
    readonly property color color: charging || full  ? Theme.good
                                 : level > Theme.batWarn ? Theme.good
                                 : level > Theme.batCrit ? Theme.warn
                                 :                         Theme.crit
}
