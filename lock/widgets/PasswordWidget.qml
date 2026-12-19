import QtQuick
import qs.components
import qs.services
import qs.style

Rectangle {
    id: root

    property real offset: 0

    implicitWidth: Theme.lock.fieldW
    implicitHeight: Theme.control.xl
    radius: height / 2
    color: "transparent"
    border.width: Theme.stroke.width
    border.color: LockService.failed ? Theme.colors.danger : input.activeFocus ? Theme.colors.hoverLine : Theme.colors.outline
    opacity: LockService.busy ? Theme.alpha.disabled : 1
    transform: Translate { x: root.offset }

    Connections {
        target: LockService

        function onFailedChanged(): void {
            if (!LockService.failed)
                return;
            input.text = "";
            shake.restart();
        }

        function onLockedChanged(): void {
            input.text = "";
        }
    }

    SequentialAnimation {
        id: shake

        NumberAnimation { target: root; property: "offset"; to: -Theme.lock.shake; duration: Theme.motion.ms(Theme.motion.fast) / 2 }
        NumberAnimation { target: root; property: "offset"; to: Theme.lock.shake; duration: Theme.motion.ms(Theme.motion.fast) }
        NumberAnimation { target: root; property: "offset"; to: 0; duration: Theme.motion.ms(Theme.motion.fast) / 2 }
    }

    TextInput {
        id: input
        anchors.fill: parent
        anchors.leftMargin: Theme.space.lg
        anchors.rightMargin: Theme.space.lg
        verticalAlignment: TextInput.AlignVCenter
        horizontalAlignment: TextInput.AlignHCenter
        clip: true
        focus: true
        enabled: !LockService.busy
        echoMode: TextInput.Password
        cursorDelegate: Item {}
        color: Theme.colors.text
        font.family: Theme.fonts.family
        font.pixelSize: Theme.fonts.lg
        onAccepted: LockService.unlock(text)
        onTextChanged: {
            if (text)
                LockService.failed = false;
        }
        Component.onCompleted: forceActiveFocus()

        StyledText {
            anchors.centerIn: parent
            visible: !input.text
            text: LockService.failed ? "Wrong password" : "Password"
            color: LockService.failed ? Theme.colors.danger : Theme.colors.textDim
            font: input.font
        }
    }
}
