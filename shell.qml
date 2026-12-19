import QtQuick
import Quickshell
import qs.components
import qs.lock
import qs.notch
import qs.panels
import qs.services

ShellRoot {
    LockOverlay {}

    Variants {
        model: Quickshell.screens

        Scope {
            id: scope

            required property ShellScreen modelData

            NotchWindow {
                id: notch
                screen: scope.modelData
            }

            ClickCatcher {
                screen: scope.modelData
                active: notch.open || notch.launching
                onPressed: notch.close()
            }

            SideWindow {
                screen: scope.modelData
                side: "left"
                open: PanelService.isOpen(side, scope.modelData.name)
                onCloseRequested: PanelService.setOpen(side, false)
            }

            SideWindow {
                screen: scope.modelData
                side: "right"
                open: PanelService.isOpen(side, scope.modelData.name)
                onCloseRequested: PanelService.setOpen(side, false)
            }

            CornerWindow {
                screen: scope.modelData
                side: "left"
                onTriggered: PanelService.toggle(side, scope.modelData.name)
            }

            CornerWindow {
                screen: scope.modelData
                side: "right"
                onTriggered: PanelService.toggle(side, scope.modelData.name)
            }
        }
    }
}
