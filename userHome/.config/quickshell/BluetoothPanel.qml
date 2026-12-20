import Quickshell.Bluetooth
import QtQuick

// Remembered (paired / bonded / trusted) Bluetooth devices for the Bluetooth tab,
// the same ones `bluetoothctl devices` lists. While the tab is open it has the keyboard:
//   j / l     select the next device
//   k / h     select the previous device
//   c         connect the selected device
//   d         disconnect the selected device
//   f         forget the selected device (unpairs it; it drops off the list)
//   esc q b   close
Column {
    id: panel

    property int selected: 0

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool powered: adapter?.enabled ?? false

    // Sorted by name so the list doesn't reshuffle as devices connect and disconnect
    readonly property var devices: Bluetooth.devices.values
        .filter(d => d.paired || d.bonded || d.trusted)
        .sort((a, b) => a.name.localeCompare(b.name))

    // Keep the highlight on the list when it shrinks (e.g. after forgetting the last one)
    onDevicesChanged: selected = Math.max(0, Math.min(selected, devices.length - 1))

    function move(step: int): void {
        if (devices.length === 0) return
        selected = Math.max(0, Math.min(selected + step, devices.length - 1))
    }

    function busy(d): bool {
        return d.state === BluetoothDeviceState.Connecting
            || d.state === BluetoothDeviceState.Disconnecting
    }

    Keys.onPressed: event => {
        const dev = devices[selected]
        switch (event.key) {
        case Qt.Key_J:
        case Qt.Key_L: move(1); break
        case Qt.Key_K:
        case Qt.Key_H: move(-1); break
        case Qt.Key_C:
            if (dev && !busy(dev) && !dev.connected) dev.connect()
            break
        case Qt.Key_D:
            if (dev && !busy(dev) && dev.connected) dev.disconnect()
            break
        case Qt.Key_F: if (dev) dev.forget(); break
        case Qt.Key_Escape:
        case Qt.Key_Q:
        case Qt.Key_B: Focus.close(); break
        default: return
        }
        event.accepted = true
    }

    // Shown instead of the list when there's nothing to pick
    Text {
        visible: !panel.powered || panel.devices.length === 0
        height: Theme.podHeight
        verticalAlignment: Text.AlignVCenter
        text: !panel.adapter ? "No Bluetooth adapter"
            : !panel.powered ? "Bluetooth is off"
            : "No remembered devices"
        color: Theme.muted
        font { family: Theme.font; pixelSize: Theme.podFontSize }
    }

    Repeater {
        model: panel.powered ? panel.devices : []

        Row {
            id: row
            required property var modelData
            required property int index
            readonly property bool selected: index === panel.selected
            readonly property bool connected: modelData.connected
            readonly property color tint: selected ? Theme.accent
                                        : connected ? Theme.fg : Theme.muted

            height: Theme.podHeight
            spacing: 6

            // Selection marker
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: row.selected ? "›" : " "
                color: Theme.accent
                font { family: Theme.font; pixelSize: Theme.podFontSize; bold: true }
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.bluetoothNameWidth
                elide: Text.ElideRight
                text: row.modelData.name || row.modelData.address
                color: row.tint
                font { family: Theme.font; pixelSize: Theme.podFontSize; bold: row.selected }
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: {
                    const d = row.modelData
                    if (d.state === BluetoothDeviceState.Connecting) return "connecting…"
                    if (d.state === BluetoothDeviceState.Disconnecting) return "disconnecting…"
                    if (!d.connected) return ""
                    return d.batteryAvailable ? `connected ${Math.round(d.battery * 100)}%` : "connected"
                }
                color: row.connected ? Theme.good : Theme.muted
                font { family: Theme.font; pixelSize: Theme.podFontSize }
            }
        }
    }
}
