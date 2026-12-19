import QtQuick
import QtQuick.Shapes
import qs.style

Shape {
    id: root

    property real bodyW
    property real bodyH
    property real bodyR
    property real flare
    property color color: Theme.colors.surface

    readonly property real x0: Math.round((width - bodyW) / 2)
    readonly property real x1: width - x0
    readonly property real h: Math.round(bodyH)
    readonly property real r: Math.max(0, Math.min(bodyR, h - flare, (x1 - x0) / 2))

    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        fillColor: root.color
        strokeWidth: -1
        startX: root.x0 - root.flare
        startY: -1

        PathLine { x: root.x0 - root.flare; y: 0 }
        PathArc { x: root.x0; y: root.flare; radiusX: root.flare; radiusY: root.flare }
        PathLine { x: root.x0; y: root.h - root.r }
        PathArc { x: root.x0 + root.r; y: root.h; radiusX: root.r; radiusY: root.r; direction: PathArc.Counterclockwise }
        PathLine { x: root.x1 - root.r; y: root.h }
        PathArc { x: root.x1; y: root.h - root.r; radiusX: root.r; radiusY: root.r; direction: PathArc.Counterclockwise }
        PathLine { x: root.x1; y: root.flare }
        PathArc { x: root.x1 + root.flare; y: 0; radiusX: root.flare; radiusY: root.flare }
        PathLine { x: root.x1 + root.flare; y: -1 }
    }
}
