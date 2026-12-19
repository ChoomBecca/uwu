import QtQuick
import qs.style

Column {
    id: root

    property string label
    property string value
    property string detail
    property real ratio: -1
    property bool caps: true
    property bool danger: false

    spacing: Theme.space.sm

    Item {
        width: root.width
        height: valueText.height

        Caption {
            anchors.left: parent.left
            anchors.right: valueText.left
            anchors.rightMargin: Theme.space.md
            anchors.baseline: valueText.baseline
            text: root.label
            elide: Text.ElideMiddle
            font.capitalization: root.caps ? Font.AllUppercase : Font.MixedCase
            font.letterSpacing: root.caps ? Theme.fonts.tracking : 0
        }

        Row {
            id: valueText
            anchors.right: parent.right
            spacing: Theme.space.sm
            baselineOffset: valueLabel.baselineOffset

            StyledText {
                id: valueLabel
                text: root.value
                font.pixelSize: Theme.fonts.sm
                font.bold: true
            }

            StyledText {
                visible: text !== ""
                text: root.detail
                color: Theme.colors.textDim
                font.pixelSize: Theme.fonts.sm
            }
        }
    }

    SegmentBar {
        width: root.width
        visible: root.ratio >= 0
        value: root.ratio
        fill: root.danger ? Theme.colors.danger : Theme.colors.text
    }
}
