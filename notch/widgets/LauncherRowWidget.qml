import QtQuick
import Quickshell.Widgets
import qs.components
import qs.services
import qs.style

Rectangle {
    id: row

    required property int index
    property string label
    property string detail
    property string source
    property string fallback
    property bool holdable: false
    property bool holding: false
    property real hold: 0
    readonly property bool selected: index === LauncherService.current
    readonly property bool filling: holdable && selected && hold > 0

    signal activated
    signal held(bool down)

    width: parent.width
    height: Theme.control.lg
    radius: Theme.notch.launchInner
    color: "transparent"
    border.width: Theme.stroke.width
    border.color: filling ? Theme.colors.danger : selected ? Theme.colors.hoverLine : "transparent"

    ClippingRectangle {
        anchors.fill: parent
        visible: row.filling
        radius: row.radius
        color: "transparent"

        Rectangle {
            width: parent.width * row.hold
            height: parent.height
            color: Theme.colors.dangerFill
        }
    }

    Thumbnail {
        visible: row.source !== "" || row.fallback !== ""
        x: Math.round((row.height - width) / 2)
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.icon.xl
        height: width
        source: row.source
        fallback: row.fallback
    }

    StyledText {
        anchors {
            left: parent.left
            leftMargin: Theme.notch.launchTextX
            right: parent.right
            rightMargin: Theme.space.pad + (detailText.visible ? detailText.width + Theme.space.sm : 0)
            verticalCenter: parent.verticalCenter
        }
        text: row.label
        elide: Text.ElideRight
    }

    StyledText {
        id: detailText
        anchors {
            right: parent.right
            rightMargin: Theme.space.pad
            verticalCenter: parent.verticalCenter
        }
        width: Math.min(implicitWidth, row.width / 2)
        visible: row.detail !== ""
        text: row.detail
        elide: Text.ElideLeft
        color: row.filling ? Theme.colors.danger : Theme.colors.textDim
        font.pixelSize: Theme.fonts.sm
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onEntered: {
            if (!row.holding)
                LauncherService.current = row.index;
        }
        onPressed: {
            if (!row.holdable)
                return;
            LauncherService.current = row.index;
            row.held(true);
        }
        onReleased: {
            if (row.holdable)
                row.held(false);
        }
        onCanceled: {
            if (row.holdable)
                row.held(false);
        }
        onClicked: {
            if (!row.holdable)
                row.activated();
        }
    }
}
