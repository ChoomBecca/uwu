import QtQuick
import qs.components
import qs.style

Item {
    id: root

    property string output

    signal actionRequested(var action)

    implicitHeight: Theme.notch.openH

    PillTabs {
        id: tabs
        x: Theme.space.pad
        y: Theme.space.pad
        width: root.width - 2 * Theme.space.pad
        labels: ["Music", "Today", "Tools"]
    }

    Item {
        x: Theme.space.pad
        y: tabs.y + tabs.height + Theme.space.gap
        width: root.width - 2 * Theme.space.pad
        height: Theme.notch.pageH

        TabPage {
            shown: tabs.current === 0

            PlayerWidget {
                anchors.fill: parent
            }
        }

        TabPage {
            shown: tabs.current === 1

            TodayWidget {
                anchors.fill: parent
            }
        }

        TabPage {
            shown: tabs.current === 2

            ToolsWidget {
                anchors.fill: parent
                output: root.output
                onActionRequested: action => root.actionRequested(action)
            }
        }
    }
}
