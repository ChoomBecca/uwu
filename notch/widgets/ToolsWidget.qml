import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services
import qs.style

Item {
    id: root

    property string output

    signal actionRequested(var action)

    GridLayout {
        anchors.fill: parent
        columns: 2
        rowSpacing: Theme.space.gap
        columnSpacing: Theme.space.gap

        QuickTile {
            Layout.fillWidth: true
            Layout.fillHeight: true
            icon: "camera"
            title: "Screenshot"
            subtitle: "Full screen"
            onClicked: root.actionRequested(() => ToolsService.screenshot())
        }

        QuickTile {
            Layout.fillWidth: true
            Layout.fillHeight: true
            icon: "scan"
            title: "Area"
            subtitle: "Select region"
            onClicked: root.actionRequested(() => ToolsService.area())
        }

        QuickTile {
            Layout.fillWidth: true
            Layout.fillHeight: true
            enabled: ToolsService.canRecord
            danger: ToolsService.recording
            icon: ToolsService.recording ? "stop" : "record"
            title: ToolsService.recording ? "Recording" : "Record"
            subtitle: ToolsService.recording ? ToolsService.clock(ToolsService.elapsed) : ToolsService.canRecord ? "Full screen" : "Not installed"
            onClicked: {
                if (ToolsService.recording)
                    ToolsService.toggleRecording(root.output);
                else
                    root.actionRequested(() => ToolsService.toggleRecording(root.output));
            }
        }

        QuickTile {
            Layout.fillWidth: true
            Layout.fillHeight: true
            icon: "pipette"
            title: "Color picker"
            subtitle: ToolsService.color || "Pick a color"
            swatch: ToolsService.color || "transparent"
            onClicked: root.actionRequested(() => ToolsService.pick())
        }
    }
}
