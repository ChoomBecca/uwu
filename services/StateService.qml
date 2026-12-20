pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    property alias dnd: adapter.dnd
    property alias caffeine: adapter.caffeine
    property alias airplaneWifi: adapter.airplaneWifi
    property alias airplaneBluetooth: adapter.airplaneBluetooth
    property alias pickedColor: adapter.pickedColor
    property alias launches: adapter.launches

    FileView {
        path: Quickshell.statePath("state.json")
        blockLoading: true
        onAdapterUpdated: writeAdapter()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter();
        }

        JsonAdapter {
            id: adapter

            property bool dnd: false
            property bool caffeine: false
            property bool airplaneWifi: true
            property bool airplaneBluetooth: true
            property string pickedColor: ""
            property var launches: ({})
        }
    }
}
