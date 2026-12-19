import QtQuick
import qs.style

StyledText {
    color: Theme.colors.textDim
    elide: Text.ElideRight
    font.pixelSize: Theme.fonts.xs
    font.bold: true
    font.letterSpacing: Theme.fonts.tracking
    font.capitalization: Font.AllUppercase
}
