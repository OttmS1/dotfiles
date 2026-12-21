import QtQuick
import QtQuick.Shapes
import QtQuick.Effects

// An outline like Hyprland's active window border: Theme.border1 to Theme.border2
// at 45° (top-left to bottom-right) across this item's box. Either an SVG `path`,
// or (no path) this item's own edge as a rounded rectangle with `radius`.
// A ShapePath stroke can't take a gradient, so the stroke is drawn as a mask
// over a gradient fill.
Item {
    id: root

    property string path
    property real radius: 0
    // The monitor's scale (Hyprland's, e.g. 1.5; Qt reports 2 there). The stroke is
    // rounded to whole screen pixels: on a fractional scale a 1px stroke straddles
    // pixel rows unevenly, so some edges look thinner than others.
    property real pixelScale: 1
    property real strokeWidth: Math.max(1, Math.round(Theme.outlineWidth * pixelScale)) / pixelScale

    // The stroke, in white: only its shape matters
    Shape {
        id: pathMask
        anchors.fill: parent
        visible: false
        layer.enabled: true
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: "transparent"
            strokeColor: "white"
            strokeWidth: root.strokeWidth
            PathSvg { path: root.path }
        }
    }

    // A plain rectangle's border is exact at every edge (a path stroke along the
    // item's edge can lose its outermost pixel row to rounding)
    Rectangle {
        id: rectMask
        anchors.fill: parent
        visible: false
        layer.enabled: true
        color: "transparent"
        radius: root.radius
        border { width: root.strokeWidth; color: "white" }
    }

    // The gradient, over the whole box
    Shape {
        id: fill
        anchors.fill: parent
        visible: false
        layer.enabled: true

        ShapePath {
            strokeColor: "transparent"
            fillGradient: LinearGradient {
                x1: 0; y1: 0
                // Along the 45° diagonal: position = (x + y) / (width + height)
                x2: (root.width + root.height) / 2; y2: x2
                GradientStop { position: 0; color: Theme.border1 }
                GradientStop { position: 1; color: Theme.border2 }
            }
            PathRectangle { width: root.width; height: root.height }
        }
    }

    MultiEffect {
        anchors.fill: parent
        source: fill
        maskEnabled: true
        maskSource: root.path !== "" ? pathMask : rectMask
        // Soft mask edge, so the stroke keeps its antialiasing: MultiEffect ramps from
        // min·(1+spread) − spread to min·(1+spread), so 0.5 and 1 give alpha 0 → 1
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1
    }
}
