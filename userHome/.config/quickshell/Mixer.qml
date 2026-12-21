import QtQuick

// pulsemixer-style controls for the volume tab. While the tab is open it has
// the keyboard:
//   j / k     select the next / previous row
//   h / l     volume down / up 5%   (H / L: 1%)
//   m         mute / unmute
//   t         Built-in Audio card: Pro Audio <-> Off
//   esc q v   close
//
// To add a feature, add a MixerRow to `rows`.
Column {
    id: mixer

    property int selected: 0

    readonly property list<MixerRow> rows: [
        MixerRow {
            label: "Master"
            volume: Audio.volume
            muted: Audio.muted
            onAdjust: delta => Audio.adjust(delta)
            onToggleMute: Audio.toggleMute()
        }
    ]

    Keys.onPressed: event => {
        const row = rows[selected]
        const step = (event.modifiers & Qt.ShiftModifier) ? 0.01 : 0.05
        switch (event.key) {
        case Qt.Key_J: selected = Math.min(selected + 1, rows.length - 1); break
        case Qt.Key_K: selected = Math.max(selected - 1, 0); break
        case Qt.Key_H: row.adjust(-step); break
        case Qt.Key_L: row.adjust(step); break
        case Qt.Key_M: row.toggleMute(); break
        case Qt.Key_T: Audio.toggleBuiltinProfile(); break
        case Qt.Key_Escape:
        case Qt.Key_Q:
        case Qt.Key_V: Focus.close(); break
        default: return
        }
        event.accepted = true
    }

    Repeater {
        model: mixer.rows

        Row {
            id: row
            required property MixerRow modelData
            required property int index
            readonly property bool selected: index === mixer.selected
            readonly property color tint: modelData.muted ? Theme.muted
                                        : selected ? Theme.accent : Theme.fg

            height: Theme.podHeight
            spacing: 6

            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.mixerLabelWidth
                text: row.modelData.label
                color: row.selected ? Theme.accent : Theme.fg
                font { family: Theme.font; pixelSize: Theme.podFontSize; bold: row.selected }
            }

            // Volume bar
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.mixerBarWidth
                height: 4
                radius: 2
                color: Theme.bg

                Rectangle {
                    width: parent.width * Math.min(1, row.modelData.volume)
                    height: parent.height
                    radius: parent.radius
                    color: row.tint

                    Behavior on width { NumberAnimation { duration: 100 } }
                }
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: row.modelData.muted ? "muted" : `${Math.round(row.modelData.volume * 100)}%`.padStart(5)
                color: row.tint
                font { family: Theme.font; pixelSize: Theme.podFontSize }
            }
        }
    }

    // Built-in Audio card profile (t toggles Pro Audio / Off)
    Row {
        visible: Audio.builtinCard !== ""
        height: visible ? Theme.podHeight : 0
        spacing: 6

        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: Theme.mixerLabelWidth
            text: "Built-in"
            color: Theme.fg
            font { family: Theme.font; pixelSize: Theme.podFontSize }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Audio.builtinProfileText
            color: Audio.builtinProfile === "off" ? Theme.muted : Theme.fg
            font { family: Theme.font; pixelSize: Theme.podFontSize }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "t"
            color: Theme.muted
            font { family: Theme.font; pixelSize: Theme.podFontSize }
        }
    }
}
