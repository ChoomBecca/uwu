import QtQuick
import qs.style

Item {
    id: root

    property var values: []

    readonly property int count: values.length
    readonly property int perRow: Math.max(1, Math.floor((width + Theme.segment.gap) / (Theme.icon.sm + Theme.segment.gap)))
    readonly property int rows: Math.max(1, Math.ceil(count / perRow))
    readonly property int columns: Math.max(1, Math.ceil(count / rows))
    readonly property real step: (width + Theme.segment.gap) / columns
    readonly property int size: Math.round(step - Theme.segment.gap)

    implicitHeight: Math.round(rows * step - Theme.segment.gap)

    Repeater {
        model: root.values

        Rectangle {
            required property real modelData
            required property int index

            readonly property int column: index % root.columns

            x: Math.round(column * root.step)
            y: Math.round(Math.floor(index / root.columns) * root.step)
            width: Math.round((column + 1) * root.step) - x - Theme.segment.gap
            height: root.size
            radius: Theme.segment.radius
            color: modelData > Theme.panel.hot ? Theme.colors.danger : Qt.tint(Theme.colors.track, Qt.alpha(Theme.colors.text, modelData))
        }
    }
}
