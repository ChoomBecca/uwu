import QtQuick.Effects
import qs.style

MultiEffect {
    shadowEnabled: true
    shadowColor: Theme.colors.shadow
    shadowOpacity: Theme.shadow.opacity
    shadowBlur: Theme.shadow.blur
    blurMax: Theme.shadow.blurMax
    shadowVerticalOffset: Theme.shadow.offsetY
}
