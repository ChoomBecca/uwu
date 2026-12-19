import QtQuick
import QtQuick.Effects
import qs.style

Item {
    id: root

    property string source

    Image {
        id: image
        anchors.fill: parent
        visible: false
        source: root.source ? "file://" + root.source : ""
        fillMode: Image.PreserveAspectCrop
        sourceSize: Qt.size(Math.ceil(root.width / Theme.lock.downscale), Math.ceil(root.height / Theme.lock.downscale))
    }

    MultiEffect {
        anchors.fill: parent
        visible: image.status === Image.Ready
        source: image
        autoPaddingEnabled: false
        blurEnabled: true
        blur: 1
        blurMax: Theme.lock.blurMax
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.alpha(Theme.colors.surface, Theme.lock.dim)
    }
}
