import QtQuick

// A tab on the bar. Closed, it's just an icon in the bar's icon column, flush
// with the strip. Open, it widens over the windows to show its content beside
// the icon, and grows upward if the content has several rows. The icon and the
// content stay vertically centered in the tab, so the bulge is always centered
// on the icon (the icon glides up as a tall tab opens). The outline in shell.qml
// wraps it with x³ flares and rounded corners.
//
// Set `y` from outside by its bottom edge (e.g. y: something - height) so it
// grows upward and the tabs below it stay put.
Item {
    id: pod

    property bool open: false
    property string icon: ""
    property color iconColor: open ? Theme.accent : Theme.fg
    property int iconSize: Theme.podIconSize   // some glyph sets run larger than others
    // Content shown beside the icon while open; rows should be Theme.podHeight tall
    default property alias content: body.data

    readonly property real openWidth: Theme.barWidth + body.childrenRect.width + Theme.podPad
    readonly property real openHeight: Math.max(Theme.podHeight, body.childrenRect.height)
    // Read by the outline in shell.qml
    readonly property real flare: Theme.podFlare
    readonly property real radius: Theme.podRadius

    signal iconClicked()

    x: Theme.columnX   // centers the icon in the strip
    width: open ? openWidth : Theme.barReserve - x   // closed: flush with the strip, no bulge
    height: open ? openHeight : Theme.podHeight
    clip: true

    Behavior on width { NumberAnimation { duration: 200; easing.type: Easing.OutQuint } }
    Behavior on height { NumberAnimation { duration: 200; easing.type: Easing.OutQuint } }

    // The icon sits in the vertical middle, in the same column as the workspace circles
    Text {
        x: (Theme.barWidth - width) / 2
        y: (pod.height - height) / 2
        text: pod.icon
        color: pod.iconColor
        font { family: Theme.font; pixelSize: pod.iconSize }

        Behavior on color { ColorAnimation { duration: 150 } }

        MouseArea {
            anchors { fill: parent; margins: -4 }
            cursorShape: Qt.PointingHandCursor
            onClicked: pod.iconClicked()
        }
    }

    Item {
        id: body
        x: Theme.barWidth
        y: (pod.height - height) / 2   // centered on the icon, like the bulge
        width: childrenRect.width
        height: childrenRect.height
        opacity: pod.open ? 1 : 0

        Behavior on opacity { NumberAnimation { duration: 150 } }
    }
}
