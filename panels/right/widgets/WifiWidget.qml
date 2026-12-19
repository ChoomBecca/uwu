import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.components
import qs.services
import qs.services.core
import qs.style

DetailPane {
    id: root

    property string asking: ""

    function subtitle(network: var): string {
        if (network.active)
            return "Connected";
        if (NetworkService.connecting === network.ssid)
            return "Connecting…";
        if (NetworkService.failed === network.ssid)
            return "Couldn't connect";
        return network.known ? "Saved" : "";
    }

    function pick(network: var): void {
        if (network.active)
            NetworkService.disconnect();
        else if (network.secure && (!network.known || NetworkService.failed === network.ssid))
            root.asking = root.asking === network.ssid ? "" : network.ssid;
        else
            NetworkService.connect(network, "");
    }

    function join(network: var, password: string): void {
        root.asking = "";
        NetworkService.connect(network, password);
    }

    title: "Wi-Fi"
    status: NetworkService.scanning ? "Scanning…" : ""
    action: "refresh"
    actionEnabled: NetworkService.enabled && !NetworkService.scanning
    onActionTriggered: NetworkService.scan()
    onVisibleChanged: asking = ""

    ServiceUser {
        service: NetworkService
        active: root.visible && NetworkService.enabled
    }

    ListView {
        anchors.fill: parent
        visible: NetworkService.enabled
        clip: true
        spacing: Theme.space.sm
        boundsBehavior: Flickable.StopAtBounds
        model: NetworkService.networks
        ScrollBar.vertical: ThinScrollBar {}

        delegate: Column {
            id: entry

            required property var modelData
            readonly property bool asking: root.asking === modelData.ssid

            width: ListView.view.width
            spacing: Theme.space.sm

            ListRow {
                width: parent.width
                icon: "wifi"
                title: entry.modelData.ssid
                subtitle: root.subtitle(entry.modelData)
                trailing: entry.modelData.signal + "%"
                secure: entry.modelData.secure
                current: entry.modelData.active
                onClicked: root.pick(entry.modelData)
            }

            RowLayout {
                width: parent.width
                visible: entry.asking
                spacing: Theme.space.sm

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: Theme.control.lg
                    radius: Theme.radius.inner
                    color: "transparent"
                    border.width: Theme.stroke.width
                    border.color: password.activeFocus ? Theme.colors.hoverLine : Theme.colors.outline

                    TextInput {
                        id: password
                        anchors.fill: parent
                        anchors.leftMargin: Theme.space.pad
                        anchors.rightMargin: Theme.space.pad
                        verticalAlignment: TextInput.AlignVCenter
                        clip: true
                        echoMode: TextInput.Password
                        color: Theme.colors.text
                        font.family: Theme.fonts.family
                        font.pixelSize: Theme.fonts.sm
                        onAccepted: root.join(entry.modelData, text)
                        Keys.onEscapePressed: root.asking = ""
                        onVisibleChanged: {
                            text = "";
                            if (visible)
                                forceActiveFocus();
                        }

                        StyledText {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: !password.text
                            text: "Password"
                            color: Theme.colors.textDim
                            font: password.font
                        }
                    }
                }

                PillButton {
                    implicitHeight: Theme.control.lg
                    text: "OK"
                    enabled: password.text.length > 0
                    onClicked: root.join(entry.modelData, password.text)
                }
            }
        }
    }

    Column {
        anchors.centerIn: parent
        visible: !NetworkService.enabled
        spacing: Theme.space.md

        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Wi-Fi is off"
            color: Theme.colors.textDim
        }

        PillButton {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Turn on"
            onClicked: NetworkService.toggle()
        }
    }
}
