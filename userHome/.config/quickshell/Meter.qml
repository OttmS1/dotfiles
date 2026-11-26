import QtQuick

// One labelled bar for an open tab: label, a filled bar, and a value,
// with the bar and value tinted by `tint`.
Row {
    id: meter

    property string label
    property real value          // 0..1
    property string valueText
    property color tint: Theme.fg

    height: Theme.podHeight
    spacing: 6

    Text {
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.mixerLabelWidth
        text: meter.label
        color: Theme.fg
        font { family: Theme.font; pixelSize: Theme.podFontSize }
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.mixerBarWidth
        height: 4
        radius: 2
        color: Theme.bg

        Rectangle {
            width: parent.width * Math.max(0, Math.min(1, meter.value))
            height: parent.height
            radius: parent.radius
            color: meter.tint

            Behavior on width { NumberAnimation { duration: 300 } }
            Behavior on color { ColorAnimation { duration: 300 } }
        }
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.meterValueWidth   // fixed, so the tab doesn't jitter as numbers change
        text: meter.valueText
        color: meter.tint
        font { family: Theme.font; pixelSize: Theme.podFontSize }

        Behavior on color { ColorAnimation { duration: 300 } }
    }
}
