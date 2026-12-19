import QtQuick
import qs.components
import qs.style

StyledText {
    property int index: 0

    function roman(n: int): string {
        const map = [[10, "X"], [9, "IX"], [5, "V"], [4, "IV"], [1, "I"]];
        let s = "";
        for (const [value, numeral] of map) {
            while (n >= value) {
                s += numeral;
                n -= value;
            }
        }
        return s;
    }

    text: roman(index)
    color: Theme.colors.textDim
    font.pixelSize: Theme.fonts.sm
    font.weight: Font.DemiBold
    font.letterSpacing: Theme.fonts.tracking
}
