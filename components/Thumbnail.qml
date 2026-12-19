import QtQuick
import qs.style

Item {
    id: root

    property string source
    property string fallback: "clock"
    property bool failed: false
    property int radius: 0

    onSourceChanged: failed = false

    Image {
        id: image
        anchors.fill: parent
        visible: root.source !== "" && !root.failed
        source: visible ? root.source : ""
        fillMode: Image.PreserveAspectFit
        sourceSize: Qt.size(width * Screen.devicePixelRatio, height * Screen.devicePixelRatio)
        asynchronous: true
        onStatusChanged: {
            if (status === Image.Error)
                root.failed = true;
        }
    }

    Rectangle {
        anchors.fill: parent
        visible: !image.visible
        radius: root.radius
        color: Theme.colors.faint

        Icon {
            anchors.centerIn: parent
            name: root.fallback
            size: Theme.icon.lg
            opacity: Theme.alpha.dim
        }
    }
}
