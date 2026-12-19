import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Notifications
import qs.components
import qs.services
import qs.style

Rectangle {
    id: root

    required property Notification notification
    readonly property bool clickable: NotificationService.defaultAction(notification) !== null

    implicitHeight: content.implicitHeight + 2 * Theme.space.pad
    radius: Theme.radius.inner
    color: Theme.colors.faint
    border.width: Theme.stroke.width
    border.color: hover.hovered ? Theme.colors.hoverLine : "transparent"

    HoverHandler {
        id: hover
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: root.clickable ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: NotificationService.activate(root.notification)
    }

    RowLayout {
        id: content
        anchors.fill: parent
        anchors.margins: Theme.space.pad
        spacing: Theme.space.md

        Thumbnail {
            Layout.alignment: Qt.AlignTop
            Layout.preferredWidth: Theme.control.lg
            Layout.preferredHeight: Theme.control.lg
            radius: Theme.radius.inset(root.radius, Theme.space.pad)
            source: NotificationService.iconFor(root.notification)
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            Caption {
                Layout.fillWidth: true
                bottomPadding: Theme.space.xs
                text: root.notification?.appName || "Unknown"
            }

            StyledText {
                Layout.fillWidth: true
                visible: text !== ""
                text: root.notification?.summary ?? ""
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
                font.bold: true
            }

            StyledText {
                Layout.fillWidth: true
                visible: text !== ""
                text: root.notification?.body ?? ""
                textFormat: Text.StyledText
                color: Theme.colors.textDim
                wrapMode: Text.Wrap
                maximumLineCount: 3
                elide: Text.ElideRight
                font.pixelSize: Theme.fonts.sm
            }

            Flow {
                Layout.fillWidth: true
                Layout.topMargin: Theme.space.sm
                visible: actions.count > 0
                spacing: Theme.space.sm

                Repeater {
                    id: actions
                    model: NotificationService.extraActions(root.notification)

                    PillButton {
                        required property NotificationAction modelData

                        text: modelData.text
                        onClicked: modelData.invoke()
                    }
                }
            }
        }

        IconButton {
            Layout.alignment: Qt.AlignTop
            implicitWidth: Theme.control.sm
            icon: "close"
            iconSize: Theme.icon.sm
            onClicked: root.notification?.dismiss()
        }
    }
}
