import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Notifications
import qs.components
import qs.services
import qs.style

Item {
    id: root

    property Notification notification: null

    implicitWidth: Theme.notch.toastW
    implicitHeight: content.implicitHeight + 2 * Theme.space.pad

    RowLayout {
        id: content
        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            margins: Theme.space.pad
        }
        spacing: Theme.space.md

        Thumbnail {
            Layout.alignment: Qt.AlignTop
            Layout.preferredWidth: Theme.control.lg
            Layout.preferredHeight: Theme.control.lg
            radius: Theme.radius.inset(Theme.notch.toastR, Theme.space.pad)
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
                maximumLineCount: 2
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
                        onClicked: OsdService.invokeToast(modelData)
                    }
                }
            }
        }
    }
}
