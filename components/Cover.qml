import QtQuick
import Quickshell.Widgets
import qs.style

ClippingRectangle {
    id: root

    property url source
    property int iconSize: Theme.icon.md
    property string fallback: "media-music"
    property bool ready: false

    radius: Theme.radius.inner
    color: ready ? "transparent" : Theme.colors.faint

    Image {
        anchors.fill: parent
        source: root.width > 0 && root.height > 0 ? root.source : ""
        fillMode: Image.PreserveAspectCrop
        sourceSize: Qt.size(root.width * Screen.devicePixelRatio, root.height * Screen.devicePixelRatio)
        asynchronous: true
        onStatusChanged: root.ready = status === Image.Ready
    }

    Icon {
        anchors.centerIn: parent
        visible: !root.ready
        name: root.fallback
        size: root.iconSize
        opacity: Theme.alpha.dim
    }
}
