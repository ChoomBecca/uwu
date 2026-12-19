import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.components
import qs.services
import qs.style

OutlineBox {
    id: root

    readonly property var live: NotificationService.notifications.values
    property var refs: ({})

    function sync(): void {
        const list = [...root.live].reverse();
        const byId = {};
        for (const n of list)
            byId[n.id] = n;
        root.refs = byId;
        for (let i = cards.count - 1; i >= 0; i--) {
            if (!byId[cards.get(i).nid])
                cards.remove(i);
        }
        list.forEach((n, i) => {
            if (i >= cards.count || cards.get(i).nid !== n.id)
                cards.insert(i, { nid: n.id });
        });
    }

    onLiveChanged: sync()
    Component.onCompleted: sync()

    ListModel {
        id: cards
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.space.pad
        spacing: Theme.space.sm

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: Theme.control.sm

            Caption {
                id: title
                anchors.verticalCenter: parent.verticalCenter
                text: "Notifications"
            }

            StyledText {
                anchors.left: title.right
                anchors.leftMargin: Theme.space.sm
                anchors.baseline: title.baseline
                visible: NotificationService.count > 0
                text: NotificationService.count
                font.pixelSize: Theme.fonts.sm
                font.bold: true
            }

            PillButton {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                visible: NotificationService.count > 0
                text: "Clear all"
                hoverDanger: true
                onClicked: NotificationService.clearAll()
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            ListView {
                anchors.fill: parent
                anchors.rightMargin: -Theme.space.sm
                clip: true
                spacing: Theme.space.sm
                boundsBehavior: Flickable.StopAtBounds
                model: cards
                ScrollBar.vertical: ThinScrollBar {}

                delegate: NotificationCardWidget {
                    required property int nid

                    width: ListView.view.width - Theme.space.sm
                    notification: root.refs[nid] ?? null
                }
            }

            StyledText {
                anchors.centerIn: parent
                visible: NotificationService.count === 0
                text: "No notifications"
                color: Theme.colors.textDim
            }
        }
    }
}
