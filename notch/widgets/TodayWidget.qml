import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.components
import qs.services
import qs.style

ColumnLayout {
    spacing: Theme.space.gap

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.leftMargin: Math.round(week.leftInset)
        Layout.rightMargin: Math.round(week.rightInset)
        spacing: Theme.space.gap

        Column {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignTop

            Caption {
                text: Qt.formatDate(clock.date, "dddd")
            }

            Row {
                spacing: Theme.space.sm

                StyledText {
                    id: day
                    text: clock.date.getDate()
                    font.pixelSize: Theme.fonts.display
                    font.bold: true
                    font.features: { "tnum": 1 }
                }

                StyledText {
                    anchors.baseline: day.baseline
                    text: Qt.formatDate(clock.date, "MMMM")
                    color: Theme.colors.textDim
                    font.pixelSize: Theme.fonts.lg
                }
            }
        }

        Column {
            Layout.alignment: Qt.AlignTop | Qt.AlignRight
            visible: WeatherService.ready

            Row {
                anchors.right: parent.right
                spacing: Theme.space.md

                Caption {
                    text: WeatherService.kind.text
                }

                Caption {
                    text: "H " + WeatherService.high + "°"
                }

                Caption {
                    text: "L " + WeatherService.low + "°"
                }
            }

            Row {
                anchors.right: parent.right
                spacing: Theme.space.sm

                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    name: WeatherService.kind.icon
                    size: Theme.icon.xxl
                }

                StyledText {
                    text: WeatherService.temp + "°"
                    font.pixelSize: Theme.fonts.display
                    font.bold: true
                }
            }
        }
    }

    WeekStrip {
        id: week
        Layout.fillWidth: true
        Layout.fillHeight: true
        date: clock.date
    }
}
