import QtQuick
import Quickshell
import qs.components
import qs.services
import qs.style

Item {
    id: root

    readonly property bool picking: LauncherService.active === "wallpaper"
    readonly property bool holdable: LauncherService.spec?.hold === true
    property bool holding: false
    property real hold: 0
    readonly property bool wallpapers: picking && picker.count > 0
    readonly property int rows: picking ? 0 : LauncherService.count
    readonly property var match: LauncherService.matches[LauncherService.current] ?? null
    readonly property bool empty: rows === 0 && LauncherService.query !== "" && !wallpapers

    function choose(command: string): void {
        input.text = ">" + command + " ";
    }

    function enter(): void {
        if (root.picking)
            picker.apply();
        else if (LauncherService.active)
            LauncherService.activate(null);
        else if (root.match)
            root.choose(root.match);
        else
            LauncherService.launch(null);
    }

    function resetHold(): void {
        fill.stop();
        drain.stop();
        root.hold = 0;
        root.holding = false;
    }

    onHoldingChanged: {
        if (root.holding) {
            drain.stop();
            fill.duration = Theme.notch.holdFill * (1 - root.hold);
            fill.start();
        } else {
            fill.stop();
            drain.duration = Theme.notch.holdDrain * root.hold;
            drain.start();
        }
    }

    NumberAnimation {
        id: fill
        target: root
        property: "hold"
        to: 1
        onFinished: {
            root.resetHold();
            LauncherService.activate(null);
        }
    }

    NumberAnimation {
        id: drain
        target: root
        property: "hold"
        to: 0
    }

    Connections {
        target: LauncherService

        function onCurrentChanged() {
            root.resetHold();
        }

        function onActiveChanged() {
            root.resetHold();
        }
    }

    function focusInput(): void {
        input.text = "";
        input.forceActiveFocus();
    }

    implicitWidth: Theme.notch.launchW
    implicitHeight: Theme.notch.peekH + (wallpapers ? Theme.notch.wallH + Theme.space.pad : rows > 0 ? rows * Theme.control.lg + Theme.space.pad : empty ? Theme.control.lg + Theme.space.pad : 0)

    Icon {
        x: Theme.space.pad + Math.round((Theme.control.lg - width) / 2)
        y: Math.round((Theme.notch.peekH - height) / 2)
        name: "search"
        size: Theme.icon.md
        opacity: input.text ? 1 : Theme.alpha.dim
    }

    TextInput {
        id: input
        anchors {
            left: parent.left
            leftMargin: Theme.space.pad + Theme.notch.launchTextX
            right: parent.right
            rightMargin: Theme.space.pad
        }
        y: Math.round((Theme.notch.peekH - height) / 2)
        clip: true
        color: Theme.colors.text
        selectionColor: Theme.colors.outline
        font.family: Theme.fonts.family
        font.pixelSize: Theme.fonts.lg
        font.bold: true

        onTextChanged: LauncherService.query = text
        Keys.onReleased: event => {
            if (root.holdable && (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) && !event.isAutoRepeat) {
                root.holding = false;
                event.accepted = true;
            }
        }
        Keys.onPressed: event => {
            if (root.holdable && (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)) {
                if (!event.isAutoRepeat && LauncherService.count)
                    root.holding = true;
                event.accepted = true;
                return;
            }
            if (event.key === Qt.Key_Escape)
                LauncherService.hide();
            else if (root.picking && event.key === Qt.Key_Left)
                picker.move(-1);
            else if (root.picking && event.key === Qt.Key_Right)
                picker.move(1);
            else if (root.match && event.key === Qt.Key_Tab)
                root.choose(root.match);
            else if (event.key === Qt.Key_Down || event.key === Qt.Key_Tab)
                LauncherService.move(1);
            else if (event.key === Qt.Key_Up || event.key === Qt.Key_Backtab)
                LauncherService.move(-1);
            else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                root.enter();
            else
                return;
            event.accepted = true;
        }

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            visible: !input.text
            text: "Search apps"
            color: Theme.colors.textDim
            font: input.font
        }
    }

    Column {
        x: Theme.space.pad
        y: Theme.notch.peekH
        width: root.width - 2 * Theme.space.pad
        visible: !root.picking

        Repeater {
            model: LauncherService.results

            LauncherRowWidget {
                required property DesktopEntry modelData

                label: modelData.name
                source: Quickshell.iconPath(modelData.icon, true)
                fallback: "app"
                onActivated: LauncherService.launch(modelData)
            }
        }

        Repeater {
            model: LauncherService.matches

            LauncherRowWidget {
                required property string modelData

                label: ">" + modelData
                onActivated: root.choose(modelData)
            }
        }

        Repeater {
            model: LauncherService.items

            LauncherRowWidget {
                required property var modelData

                label: modelData.label
                detail: modelData.detail ?? ""
                source: modelData.source ?? ""
                fallback: modelData.fallback ?? ""
                holdable: root.holdable
                holding: root.holding
                hold: root.hold
                onHeld: down => root.holding = down
                onActivated: LauncherService.activate(modelData)
            }
        }
    }

    StyledText {
        x: Theme.space.pad + Theme.notch.launchTextX
        y: Theme.notch.peekH
        height: Theme.control.lg
        visible: root.empty
        verticalAlignment: Text.AlignVCenter
        text: LauncherService.emptyText
        color: Theme.colors.textDim
        font.pixelSize: Theme.fonts.sm
    }

    WallpaperWidget {
        id: picker
        x: Theme.space.pad
        y: Theme.notch.peekH
        width: root.width - 2 * Theme.space.pad
        visible: root.picking
    }
}
