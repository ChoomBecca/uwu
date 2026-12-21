import QtQuick
import qs.components
import qs.services
import qs.style

PathView {
    id: root

    readonly property int itemH: Theme.notch.wallH
    readonly property int itemW: Math.round(itemH * Screen.width / Screen.height)
    readonly property real step: itemW * (1 + Theme.notch.wallScale) / 2 + Theme.space.sm
    readonly property real mid: width / 2
    property bool instant: true

    function move(step: int): void {
        if (step > 0)
            root.incrementCurrentIndex();
        else
            root.decrementCurrentIndex();
    }

    function jump(): void {
        if (!root.visible || !root.count)
            return;
        root.instant = true;
        root.currentIndex = Math.max(0, WallpaperService.indexOf(WallpaperService.current));
        Qt.callLater(() => root.instant = false);
    }

    function apply(): void {
        if (!root.currentItem)
            return;
        WallpaperService.set(root.currentItem.path);
        LauncherService.hide();
    }

    height: itemH
    clip: true
    model: visible ? WallpaperService.model : null
    pathItemCount: Math.min(count, Theme.notch.wallItems)
    preferredHighlightBegin: 0.5
    preferredHighlightEnd: 0.5
    highlightRangeMode: PathView.StrictlyEnforceRange
    highlightMoveDuration: instant ? 0 : Theme.motion.ms(Theme.motion.normal)

    onVisibleChanged: Qt.callLater(jump)
    onCountChanged: Qt.callLater(jump)

    path: Path {
        startX: root.mid - 1.5 * root.step
        startY: root.height / 2

        PathAttribute { name: "itemScale"; value: Theme.notch.wallScale }
        PathAttribute { name: "itemOpacity"; value: Theme.alpha.dim }
        PathLine { x: root.mid - root.step; y: root.height / 2 }
        PathAttribute { name: "itemScale"; value: Theme.notch.wallScale }
        PathAttribute { name: "itemOpacity"; value: Theme.alpha.dim }
        PathLine { x: root.mid; y: root.height / 2 }
        PathAttribute { name: "itemScale"; value: 1 }
        PathAttribute { name: "itemOpacity"; value: 1 }
        PathLine { x: root.mid + root.step; y: root.height / 2 }
        PathAttribute { name: "itemScale"; value: Theme.notch.wallScale }
        PathAttribute { name: "itemOpacity"; value: Theme.alpha.dim }
        PathLine { x: root.mid + 1.5 * root.step; y: root.height / 2 }
        PathAttribute { name: "itemScale"; value: Theme.notch.wallScale }
        PathAttribute { name: "itemOpacity"; value: Theme.alpha.dim }
    }

    delegate: Item {
        id: item

        required property string filePath
        required property url fileUrl
        required property int index
        readonly property string path: filePath
        readonly property bool selected: PathView.isCurrentItem

        width: root.itemW
        height: root.itemH
        scale: PathView.itemScale ?? 1
        opacity: PathView.itemOpacity ?? 1
        z: scale

        Cover {
            anchors.fill: parent
            radius: Theme.notch.launchInner
            source: item.fileUrl
            fallback: "image"
        }

        Rectangle {
            anchors.fill: parent
            radius: Theme.notch.launchInner
            color: "transparent"
            border.width: Theme.stroke.width
            border.color: item.selected ? Theme.colors.hoverLine : "transparent"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (item.selected)
                    root.apply();
                else
                    root.currentIndex = item.index;
            }
        }
    }
}
