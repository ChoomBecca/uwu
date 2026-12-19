import QtQuick
import Quickshell
import qs.components
import qs.services
import qs.style

Item {
    id: root

    readonly property int rows: LauncherService.results.length
    readonly property bool empty: rows === 0 && LauncherService.query !== ""
    readonly property int textX: Theme.control.lg + Theme.space.sm

    function focusInput(): void {
        input.text = "";
        input.forceActiveFocus();
    }

    implicitWidth: Theme.notch.launchW
    implicitHeight: Theme.notch.peekH + (rows > 0 ? rows * Theme.control.lg + Theme.space.pad : empty ? Theme.control.lg + Theme.space.pad : 0)

    Icon {
        x: Theme.space.pad + Math.round((Theme.control.lg - width) / 2)
        y: Math.round((Theme.notch.peekH - height) / 2)
        name: "search"
        size: Theme.icon.md
        opacity: input.text ? 1 : Theme.alpha.dim
    }

    TextInput {
        id: input
        anchors {
            left: parent.left
            leftMargin: Theme.space.pad + root.textX
            right: parent.right
            rightMargin: Theme.space.pad
        }
        y: Math.round((Theme.notch.peekH - height) / 2)
        clip: true
        color: Theme.colors.text
        selectionColor: Theme.colors.outline
        font.family: Theme.fonts.family
        font.pixelSize: Theme.fonts.lg
        font.bold: true

        onTextChanged: LauncherService.query = text
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Escape)
                LauncherService.hide();
            else if (event.key === Qt.Key_Down || event.key === Qt.Key_Tab)
                LauncherService.move(1);
            else if (event.key === Qt.Key_Up || event.key === Qt.Key_Backtab)
                LauncherService.move(-1);
            else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                LauncherService.launch(null);
            else
                return;
            event.accepted = true;
        }

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            visible: !input.text
            text: "Search apps"
            color: Theme.colors.textDim
            font: input.font
        }
    }

    Column {
        x: Theme.space.pad
        y: Theme.notch.peekH
        width: root.width - 2 * Theme.space.pad

        Repeater {
            model: LauncherService.results

            Rectangle {
                id: row

                required property DesktopEntry modelData
                required property int index
                readonly property bool selected: index === LauncherService.current

                width: parent.width
                height: Theme.control.lg
                radius: Theme.radius.inset(Theme.notch.launchR, Theme.space.pad)
                color: "transparent"
                border.width: Theme.stroke.width
                border.color: selected ? Theme.colors.hoverLine : "transparent"

                Thumbnail {
                    x: Math.round((row.height - width) / 2)
                    anchors.verticalCenter: parent.verticalCenter
                    width: Theme.icon.xl
                    height: width
                    source: Quickshell.iconPath(row.modelData.icon, true)
                    fallback: "app"
                }

                StyledText {
                    anchors {
                        left: parent.left
                        leftMargin: root.textX
                        right: parent.right
                        rightMargin: Theme.space.pad
                        verticalCenter: parent.verticalCenter
                    }
                    text: row.modelData.name
                    elide: Text.ElideRight
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: LauncherService.current = row.index
                    onClicked: LauncherService.launch(row.modelData)
                }
            }
        }
    }

    StyledText {
        x: Theme.space.pad + root.textX
        y: Theme.notch.peekH
        height: Theme.control.lg
        visible: root.empty
        verticalAlignment: Text.AlignVCenter
        text: "No apps match “" + LauncherService.query + "”"
        color: Theme.colors.textDim
        font.pixelSize: Theme.fonts.sm
    }
}
