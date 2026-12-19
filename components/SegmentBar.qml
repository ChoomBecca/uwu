import QtQuick
import qs.style

Item {
    id: root

    property real value: 0
    property color fill: Theme.colors.text

    readonly property int count: Math.max(1, Math.floor((width + Theme.segment.gap) / (Theme.segment.width + Theme.segment.gap)))
    readonly property real step: (width + Theme.segment.gap) / count
    readonly property int filled: Math.round(Math.max(0, Math.min(1, value)) * count)

    implicitHeight: Theme.segment.height

    Repeater {
        model: root.count

        Rectangle {
            required property int index

            x: Math.round(index * root.step)
            width: Math.round((index + 1) * root.step) - x - Theme.segment.gap
            height: root.height
            radius: Theme.segment.radius
            color: index < root.filled ? root.fill : Theme.colors.track
        }
    }
}
