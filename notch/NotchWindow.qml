import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.notch.widgets
import qs.services
import qs.style

PanelWindow {
    id: root

    property bool open: false
    property bool peek: false
    property var pending: null

    readonly property int openW: Theme.panel.widthFor(screen ? screen.width : Theme.panel.maxW)
    readonly property int maxW: Math.max(openW, Theme.notch.launchW, Theme.notch.toastW)
    readonly property int maxR: Math.max(Theme.notch.openR, Theme.notch.launchR, Theme.notch.toastR)
    readonly property int maxH: Math.max(Theme.notch.openH, Theme.notch.peekH + LauncherService.maxRows * Theme.control.lg + Theme.space.pad)

    readonly property bool launching: LauncherService.open && (!LauncherService.screenName || !screen || LauncherService.screenName === screen.name)
    readonly property bool here: !OsdService.screen || !screen || OsdService.screen === screen.name
    readonly property bool toasting: here && OsdService.toastShowing && OsdService.toast !== null
    readonly property bool osd: here && OsdService.showing
    readonly property string mode: launching ? "launch" : open ? "open" : toasting ? "toast" : peek && !pending && MprisService.hasPlayer ? "peek" : osd ? "osd" : "idle"

    property real bodyW: pick({
        idle: idle.implicitWidth,
        peek: Theme.notch.peekW,
        osd: Theme.notch.osdW,
        toast: toast.implicitWidth,
        open: root.openW,
        launch: Theme.notch.launchW
    })
    property real bodyH: pick({
        idle: Theme.notch.idleH,
        peek: Theme.notch.peekH,
        osd: Theme.notch.peekH,
        toast: toast.implicitHeight,
        open: Theme.notch.openH,
        launch: launcher.implicitHeight
    })
    property real bodyR: pick({
        idle: Theme.notch.idleR,
        peek: Theme.notch.peekR,
        osd: Theme.notch.peekR,
        toast: Theme.notch.toastR,
        open: Theme.notch.openR,
        launch: Theme.notch.launchR
    })

    readonly property bool settled: !widthAnim.running && !heightAnim.running

    Behavior on bodyW { BounceAnim { id: widthAnim } }
    Behavior on bodyH { BounceAnim { id: heightAnim } }
    Behavior on bodyR { Anim {} }

    function pick(values: var): real {
        return values[mode];
    }

    function runClosed(action: var): void {
        root.pending = action;
        root.close();
        Qt.callLater(root.flush);
    }

    function flush(): void {
        if (root.pending && root.settled && !root.open)
            settle.restart();
    }

    onSettledChanged: flush()

    function close(): void {
        root.open = false;
        if (root.launching)
            LauncherService.hide();
    }

    onOpenChanged: {
        if (root.open)
            keys.forceActiveFocus();
    }

    onLaunchingChanged: {
        if (!root.launching)
            return;
        root.open = false;
        Qt.callLater(launcher.focusInput);
    }

    component View: Item {
        required property string name

        x: Math.round((zone.width - width) / 2)
        width: childrenRect.width
        height: childrenRect.height
        opacity: root.mode === name ? 1 : 0
        visible: root.mode === name || opacity > 0

        Behavior on opacity { Anim {} }
    }

    anchors.top: true
    implicitWidth: maxW + 2 * maxR + 2 * Theme.shadow.pad
    implicitHeight: maxH + Theme.shadow.pad
    color: "transparent"

    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "costasiella-notch"
    WlrLayershell.keyboardFocus: launching || open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    mask: Region { item: zone }

    Item {
        id: keys
        focus: true
        Keys.onEscapePressed: root.close()
    }

    Timer {
        id: settle
        interval: Theme.notch.settleDelay
        onTriggered: {
            const action = root.pending;
            root.pending = null;
            if (action)
                action();
        }
    }

    Timer {
        id: enterTimer
        interval: Theme.notch.enterDelay
        onTriggered: root.peek = true
    }

    Timer {
        id: leaveTimer
        interval: Theme.notch.leaveDelay
        onTriggered: root.peek = false
    }

    Item {
        anchors.fill: parent
        layer.enabled: true
        layer.effect: Shadow {}

        NotchShape {
            anchors.fill: parent
            bodyW: root.bodyW
            bodyH: root.bodyH
            bodyR: root.bodyR
            flare: root.bodyR
        }
    }

    Item {
        id: zone

        x: Math.round((root.width - root.bodyW) / 2)
        width: root.width - 2 * x
        height: Math.round(root.bodyH)
        clip: true

        View {
            name: "idle"

            IdleWidget {
                id: idle
                workspace: NiriService.activeIdx(root.screen ? root.screen.name : "")
            }
        }

        View {
            name: "peek"

            MiniPlayerWidget {}
        }

        View {
            name: "osd"

            OsdWidget {
                entry: OsdService.current
            }
        }

        View {
            name: "toast"

            ToastWidget {
                id: toast
                notification: OsdService.toast
            }
        }

        View {
            name: "open"

            PagesWidget {
                implicitWidth: root.openW
                output: root.screen ? root.screen.name : ""
                onActionRequested: action => root.runClosed(action)
            }
        }

        View {
            name: "launch"

            LauncherWidget {
                id: launcher
            }
        }

        HoverHandler {
            onHoveredChanged: {
                if (root.toasting)
                    OsdService.holdToast(hovered);
                if (hovered) {
                    leaveTimer.stop();
                    enterTimer.restart();
                } else {
                    enterTimer.stop();
                    leaveTimer.restart();
                }
            }
        }

        TapHandler {
            enabled: !root.open && !root.launching
            onTapped: {
                if (root.mode === "toast")
                    OsdService.activateToast();
                else
                    root.open = true;
            }
        }
    }
}
