import QtQuick
import qs.services
import qs.style

Item {
    id: root

    property int workspace: 0
    readonly property bool showWorkspace: workspace > 0
    readonly property bool showRecording: ToolsService.recording
    readonly property bool showEqualizer: MprisService.isPlaying && !showRecording
    readonly property real rightW: showRecording ? rec.width : showEqualizer ? eq.implicitWidth : 0
    readonly property int slotW: showWorkspace || rightW > 0 ? Math.ceil(Math.max(showWorkspace ? ws.implicitWidth : 0, rightW)) + Theme.space.sm : 0

    implicitWidth: Math.ceil(clock.implicitWidth) + 2 * (Theme.notch.padX + slotW)
    implicitHeight: Theme.notch.idleH

    ClockWidget {
        id: clock
        x: Math.round((root.width - width) / 2)
        y: Math.round((root.height - height) / 2)
    }

    WorkspaceWidget {
        id: ws
        index: root.workspace
        visible: root.showWorkspace
        x: Math.round(clock.x - Theme.space.sm - width)
        y: Math.round((root.height - height) / 2)
    }

    EqualizerWidget {
        id: eq
        active: root.showEqualizer && root.visible
        visible: root.showEqualizer
        x: Math.round(clock.x + clock.width + Theme.space.sm)
        y: Math.round((root.height - height) / 2)
    }

    Rectangle {
        id: rec
        visible: root.showRecording
        x: Math.round(clock.x + clock.width + Theme.space.sm)
        y: Math.round((root.height - height) / 2)
        width: Theme.space.sm
        height: width
        radius: width / 2
        color: Theme.colors.danger
    }
}
