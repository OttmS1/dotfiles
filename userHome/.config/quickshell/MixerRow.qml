import QtQuick

// One row in the volume tab (see Mixer.qml). Bind volume/muted to the thing it
// controls and handle onAdjust / onToggleMute.
QtObject {
    property string label
    property real volume       // 0..1
    property bool muted

    signal adjust(real delta)  // h / l
    signal toggleMute()        // m
}
