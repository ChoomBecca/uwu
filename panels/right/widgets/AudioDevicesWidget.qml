import QtQuick
import QtQuick.Controls
import Quickshell.Services.Pipewire
import qs.components
import qs.services
import qs.style

DetailPane {
    id: root

    property bool input: false

    title: input ? "Input" : "Output"

    ListView {
        anchors.fill: parent
        clip: true
        spacing: Theme.space.sm
        boundsBehavior: Flickable.StopAtBounds
        model: root.input ? AudioService.inputs : AudioService.outputs
        ScrollBar.vertical: ThinScrollBar {}

        delegate: ListRow {
            required property PwNode modelData

            width: ListView.view.width
            icon: root.input ? "mic" : "speaker"
            title: AudioService.label(modelData)
            current: modelData === (root.input ? AudioService.source : AudioService.sink)
            onClicked: AudioService.setDefault(modelData)
        }
    }
}
