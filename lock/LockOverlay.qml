import QtQuick
import Quickshell.Wayland
import qs.lock.widgets
import qs.notch.widgets
import qs.services
import qs.style

WlSessionLock {
    locked: LockService.locked

    WlSessionLockSurface {
        id: surface

        color: Theme.colors.surface

        BackdropWidget {
            anchors.fill: parent
            source: LockService.wallpapers[surface.screen?.name ?? ""] ?? ""
        }

        Column {
            anchors.centerIn: parent
            spacing: Theme.space.xl

            LockClockWidget {
                anchors.horizontalCenter: parent.horizontalCenter
            }

            PasswordWidget {
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }

        MiniPlayerWidget {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Theme.space.xl
            visible: MprisService.hasPlayer
        }
    }
}
