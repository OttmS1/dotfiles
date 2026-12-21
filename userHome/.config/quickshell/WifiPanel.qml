import QtQuick

// Wi-Fi networks for the Wi-Fi tab (see Wifi.qml for the order). While the tab is
// open it has the keyboard:
//   j / l     select the next network
//   k / h     select the previous network
//   c         connect (asks for a password first on a new secured network:
//             enter connects, esc cancels)
//   d         disconnect
//   f         forget a saved network
//   r         scan again
//   t         turn Wi-Fi on / off
//   esc q i   close
// Only Theme.wifiRows networks show at once; the list scrolls with the selection.
Column {
    id: panel

    property bool open: false
    onOpenChanged: if (!open) cancelPrompt()

    readonly property var networks: Wifi.powered ? Wifi.networks : []

    // The selection follows a network (by id), not a row, so it stays put when a
    // scan reorders the list
    property string selectedId: ""
    readonly property int selected: Math.max(0, networks.findIndex(n => n.id === selectedId))
    readonly property var current: networks[selected] ?? null

    // First row shown; moved just enough to keep the selection in view
    property int first: 0
    onSelectedChanged: {
        if (selected < first) first = selected
        else if (selected >= first + Theme.wifiRows) first = selected - Theme.wifiRows + 1
    }
    onNetworksChanged: first = Math.max(0, Math.min(first, networks.length - Theme.wifiRows))

    function move(step: int): void {
        if (networks.length === 0) return
        selectedId = networks[Math.max(0, Math.min(selected + step, networks.length - 1))].id
    }

    // The network a password is being typed for ("" when none)
    property var prompting: null
    function cancelPrompt(): void {
        prompting = null
        password.text = ""
        if (open) panel.forceActiveFocus()
    }

    Keys.onPressed: event => {
        const n = current
        switch (event.key) {
        case Qt.Key_J:
        case Qt.Key_L: move(1); break
        case Qt.Key_K:
        case Qt.Key_H: move(-1); break
        case Qt.Key_C:
            if (Wifi.needsPassphrase(n)) { prompting = n; Wifi.error = ""; password.forceActiveFocus() }
            else Wifi.connect(n)
            break
        case Qt.Key_D: Wifi.disconnect(n); break
        case Qt.Key_F: Wifi.forget(n); break
        case Qt.Key_R: Wifi.scan(); break
        case Qt.Key_T: Wifi.togglePower(); break
        case Qt.Key_Escape:
        case Qt.Key_Q:
        case Qt.Key_I: Focus.close(); break
        default: return
        }
        event.accepted = true
    }

    // Status line: device and state, or why there's nothing to list
    Text {
        height: Theme.podHeight
        verticalAlignment: Text.AlignVCenter
        text: !Wifi.available ? "iwd isn't running"
            : !Wifi.powered ? "Wi-Fi is off  (t: turn on)"
            : `${Wifi.deviceName}  ${Wifi.stationState}${Wifi.scanning ? "  scanning…" : ""}`
              + (panel.networks.length > Theme.wifiRows ? `  ${panel.selected + 1}/${panel.networks.length}` : "")
        color: Theme.muted
        font { family: Theme.font; pixelSize: Theme.podFontSize }
    }

    Repeater {
        model: panel.networks.slice(panel.first, panel.first + Theme.wifiRows)

        Row {
            id: row
            required property var modelData
            readonly property bool selected: modelData.id === panel.current?.id
            readonly property color tint: selected ? Theme.accent
                                        : modelData.connected ? Theme.fg
                                        : modelData.inRange ? Theme.fg : Theme.muted

            height: Theme.podHeight
            spacing: 6

            // Selection marker
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: row.selected ? "›" : " "
                color: Theme.accent
                font { family: Theme.font; pixelSize: Theme.podFontSize; bold: true }
            }

            // Signal strength (blank when out of range)
            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.podFontSize + 2
                text: row.modelData.inRange ? Wifi.barsIcon(row.modelData.dbm) : ""
                color: row.modelData.inRange && Wifi.bars(row.modelData.dbm) <= 1 ? Theme.warn : row.tint
                font { family: Theme.font; pixelSize: Theme.podFontSize }
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.wifiNameWidth
                elide: Text.ElideRight
                text: row.modelData.name
                color: row.tint
                font { family: Theme.font; pixelSize: Theme.podFontSize; bold: row.selected }
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                readonly property var n: row.modelData
                text: Wifi.pending === n.id ? "connecting…"
                    : n.connected ? (Wifi.stationState === "connected" ? "connected" : Wifi.stationState + "…")
                    : n.known ? (n.inRange ? "saved" : "saved, away")
                    : n.type === "open" ? "open"
                    : n.type === "8021x" ? "enterprise"
                    : ""
                color: n.connected ? Theme.good : Theme.muted
                font { family: Theme.font; pixelSize: Theme.podFontSize }
            }
        }
    }

    // Password for a new secured network
    Row {
        visible: panel.prompting !== null
        height: visible ? Theme.podHeight : 0
        spacing: 6

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: `Password for ${panel.prompting?.name ?? ""}:`
            color: Theme.fg
            font { family: Theme.font; pixelSize: Theme.podFontSize }
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: Theme.wifiPasswordWidth
            height: Theme.podHeight - 2
            radius: 3
            color: Theme.bg
            border { width: 1; color: password.activeFocus ? Theme.accent : Theme.muted }

            TextInput {
                id: password
                anchors { fill: parent; leftMargin: 4; rightMargin: 4 }
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                echoMode: TextInput.Password
                color: Theme.fg
                selectionColor: Theme.accent
                font { family: Theme.font; pixelSize: Theme.podFontSize }

                Keys.onReturnPressed: submit()
                Keys.onEnterPressed: submit()
                Keys.onEscapePressed: panel.cancelPrompt()

                function submit(): void {
                    Wifi.connectWithPassphrase(panel.prompting, text)
                    panel.cancelPrompt()
                }
            }
        }
    }

    // Last action's error (wrong password, out of range, ...)
    Text {
        visible: Wifi.error !== ""
        height: visible ? Theme.podHeight : 0
        verticalAlignment: Text.AlignVCenter
        text: Wifi.error
        color: Theme.crit
        font { family: Theme.font; pixelSize: Theme.podFontSize }
    }
}
