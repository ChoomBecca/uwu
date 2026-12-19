import QtQuick
import qs.style

Item {
    id: root

    property real value: 0
    property real minimum: 0
    property real wheelStep: 0.05
    property color fill: Theme.colors.text
    readonly property bool dragging: area.pressed
    readonly property real shown: dragging ? area.dragValue : value

    signal moved(real value)
    signal committed(real value)

    function clamp(v: real): real {
        return Math.max(root.minimum, Math.min(1, v));
    }

    implicitHeight: Theme.segment.height
    opacity: enabled ? 1 : Theme.alpha.disabled

    SegmentBar {
        anchors.fill: parent
        value: root.shown
        fill: root.fill
    }

    MouseArea {
        id: area

        property real dragValue: 0

        function update(x: real): void {
            dragValue = root.clamp(x / root.width);
            root.moved(dragValue);
        }

        anchors.fill: parent
        anchors.topMargin: -Theme.space.sm
        anchors.bottomMargin: -Theme.space.sm
        cursorShape: Qt.PointingHandCursor
        preventStealing: true

        onPressed: mouse => update(mouse.x)
        onPositionChanged: mouse => update(mouse.x)
        onReleased: root.committed(dragValue)
        onWheel: wheel => {
            const v = root.clamp(root.value + Math.sign(wheel.angleDelta.y) * root.wheelStep);
            root.moved(v);
            root.committed(v);
        }
    }
}
