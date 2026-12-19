import QtQuick
import qs.style

Item {
    id: root

    property var values: []
    property var values2: []
    property real maxValue: 1

    readonly property bool mirrored: values2.length > 0
    readonly property int cols: Math.max(1, Math.floor((width + Theme.segment.gap) / (Theme.segment.width + Theme.segment.gap)))
    readonly property real step: (width + Theme.segment.gap) / cols
    readonly property real half: mirrored ? Math.floor(height / 2) : height
    readonly property real peak: {
        if (maxValue > 0)
            return maxValue;
        return Math.max(1, ...values.slice(-cols), ...values2.slice(-cols));
    }

    function at(list: var, i: int): real {
        const k = list.length - cols + i;
        return k >= 0 ? list[k] : -1;
    }

    function barH(v: real): int {
        return Math.max(Theme.segment.radius * 2, Math.round(root.half * Math.min(1, v / root.peak)));
    }

    implicitHeight: Theme.panel.graphH

    Repeater {
        model: root.cols

        Item {
            id: col

            required property int index
            readonly property real up: root.at(root.values, index)
            readonly property real down: root.mirrored ? root.at(root.values2, index) : -1

            x: Math.round(index * root.step)
            width: Math.round((index + 1) * root.step) - x - Theme.segment.gap
            height: root.height

            Rectangle {
                visible: col.up >= 0
                y: root.half - height
                width: parent.width
                height: root.barH(col.up)
                radius: Theme.segment.radius
                color: Theme.colors.text
            }

            Rectangle {
                visible: col.down >= 0
                y: root.half + Theme.stroke.width
                width: parent.width
                height: root.barH(col.down)
                radius: Theme.segment.radius
                color: Theme.colors.textDim
            }
        }
    }
}
