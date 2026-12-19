import QtQuick
import Quickshell
import qs.components
import qs.style

Tile {
    id: root

    property string icon
    property list<string> command
    property bool armed: false

    danger: armed
    onClicked: {
        if (root.armed) {
            root.armed = false;
            Quickshell.execDetached(root.command);
        } else {
            root.armed = true;
            disarm.restart();
        }
    }

    Timer {
        id: disarm
        interval: Theme.panel.armTimeout
        onTriggered: root.armed = false
    }

    Icon {
        anchors.centerIn: parent
        visible: !root.armed
        name: root.icon
        size: Theme.icon.lg
    }

    StyledText {
        anchors.centerIn: parent
        visible: root.armed
        text: "Sure?"
        font.bold: true
    }
}
