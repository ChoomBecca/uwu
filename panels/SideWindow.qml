import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.panels.left
import qs.panels.right
import qs.style

PanelWindow {
    id: root

    required property string side
    property bool open: false
    signal closeRequested

    readonly property bool isLeft: side === "left"
    readonly property int panelW: Theme.panel.widthFor(screen ? screen.width : Theme.panel.maxW)
    readonly property int pad: Theme.shadow.pad

    property real progress: open ? 1 : 0
    Behavior on progress {
        Anim { duration: Theme.motion.ms(Theme.motion.panel) }
    }

    readonly property real panelX: isLeft ? -(1 - progress) * width : (1 - progress) * width + pad
    readonly property real maskX: Math.max(0, panelX)
    readonly property real maskW: Math.max(0, Math.min(width, panelX + panelW) - maskX)

    property bool held: false

    onOpenChanged: {
        if (open) {
            hold.stop();
            held = true;
        } else {
            hold.restart();
        }
    }

    visible: open || progress > 0 || held
    anchors {
        top: true
        bottom: true
        left: isLeft
        right: !isLeft
    }
    implicitWidth: panelW + pad
    color: "transparent"

    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "costasiella-panel-" + side
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    mask: Region {
        x: root.maskX
        width: root.maskW
        height: root.height

        Region {
            intersection: Intersection.Subtract
            x: root.isLeft ? 0 : root.width - width
            y: root.height - height
            width: Theme.panel.corner
            height: Theme.panel.corner
        }
    }

    Timer {
        id: hold
        interval: Theme.panel.holdMs
        onTriggered: root.held = false
    }

    Item {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: root.closeRequested()
    }

    EdgeShadow {
        x: root.isLeft ? root.panelX + root.panelW : root.panelX - width
        height: root.height
        mirrored: !root.isLeft
    }

    Rectangle {
        x: root.panelX
        width: root.panelW
        height: root.height
        color: Theme.colors.surface
    }

    Loader {
        x: root.panelX + Theme.space.gap
        y: Theme.space.gap
        width: root.panelW - 2 * Theme.space.gap
        height: root.height - 2 * Theme.space.gap
        sourceComponent: root.isLeft ? leftPanel : rightPanel
    }

    Component {
        id: leftPanel
        LeftPanel {
            open: root.open
        }
    }

    Component {
        id: rightPanel
        RightPanel {
            open: root.open
        }
    }
}
