pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: theme

    component Colors: QtObject {
        property color surface: "#000000"
        property color text: "#f2f3f4"
        property color shadow: "#000000"
        property color danger: "#ca4153"
        readonly property color textDim: Qt.alpha(text, 0.6)
        readonly property color outline: Qt.tint(surface, Qt.alpha(text, 0.25))
        readonly property color hoverLine: Qt.alpha(text, 0.42)
        readonly property color track: Qt.alpha(text, 0.14)
        readonly property color faint: Qt.alpha(text, 0.08)
        readonly property color handle: Qt.alpha(text, 0.4)
        readonly property color selected: Qt.alpha(text, 0.12)
        readonly property color dangerFill: Qt.alpha(danger, 0.16)
    }

    component Alpha: QtObject {
        property real disabled: 0.4
        property real dim: 0.6
    }

    component Fonts: QtObject {
        property string family: "Serif"
        property int xs: 10
        property int sm: 12
        property int md: 13
        property int lg: 14
        property int xl: 16
        property int display: 40
        property int tracking: 1
    }

    component Space: QtObject {
        property int xs: 4
        property int sm: 8
        property int md: 12
        property int lg: 16
        property int xl: 24
        readonly property int gap: md
        readonly property int pad: md
    }

    component Radius: QtObject {
        property int box: 20
        property int inner

        function inset(outer: int, pad: int): int {
            return Math.max(0, outer - pad);
        }
    }

    component Stroke: QtObject {
        property int width: 1
        property int scrollbar: 4
    }

    component Icons: QtObject {
        property int sm: 12
        property int md: 14
        property int lg: 16
        property int xl: 24
        property int xxl: 40
    }

    component Control: QtObject {
        property int sm: 24
        property int md: 28
        property int lg: 32
        property int xl: 40
    }

    component Segment: QtObject {
        property int width: 4
        property int gap: 2
        property int radius: 2
        property int height: 10
    }

    component Equalizer: QtObject {
        property int barW: 3
        property int gap: 2
        property int minH: 3
    }

    component Motion: QtObject {
        property real factor: 1
        property int fast: 120
        property int normal: 180
        property int panel: 340
        property int bounce: 380
        property real overshoot: 1.2
        property var ease: [0.6, 0, 0.4, 1, 1, 1]
        property real pressScale: 0.96

        function ms(d: int): int {
            return Math.round(d * factor);
        }
    }

    component Shadows: QtObject {
        property real opacity: 0.65
        property real blur: 1
        property int blurMax: 32
        property int offsetY: 10
        property int pad: 40
    }

    component Notch: QtObject {
        property int padX: 18
        property int idleH: 32
        property int idleR: 14
        property int peekW: 360
        property int peekH: 52
        property int peekR: 20
        property int openH
        property int openR
        property int pageH
        property int osdW: 300
        property int launchW: 440
        property int launchR: 22
        property int launchInner
        property int launchTextX
        property int wallH: 96
        property int searchDelay: 150
        property int holdFill: 900
        property int holdDrain: 1200
        property int focusWait: 3000
        property int wallItems: 3
        property real wallScale: 0.75
        property int toastW: 420
        property int toastR: 22
        property int osdTimeout: 1500
        property int toastTimeout: 5000
        property int enterDelay: 60
        property int leaveDelay: 260
        property int settleDelay: 120
        property int weatherMs: 1800000
        property int weatherRetryMs: 60000
        property int launchDecayDays: 30
    }

    component Lock: QtObject {
        property int clock: 96
        property int fieldW: 300
        property real dim: 0.35
        property int blurMax: 64
        property int downscale: 4
        property int shake: 8
        property int idleSec: 300
        property int screenOffSec: 600
        property int sleepDelay: 300
    }

    component Panel: QtObject {
        property real fraction: 0.22
        property int maxW: 460
        property int corner: 2
        property int cornerDelay: 150
        property int holdMs: 20000
        property int tileH: 56
        property int rowH: 44
        property int scanMs: 15000
        property int armTimeout: 3000
        property int graphH: 40
        property real hot: 0.9
        property real warn: 0.33
        property real low: 0.15
        property real critical: 0.05

        function widthFor(screenW: real): int {
            return Math.round(Math.min(screenW * fraction, maxW));
        }
    }

    readonly property Colors colors: Colors {}
    readonly property Alpha alpha: Alpha {}
    readonly property Fonts fonts: Fonts {}
    readonly property Space space: Space {}
    readonly property Radius radius: Radius {
        inner: inset(box, theme.space.pad)
    }
    readonly property Stroke stroke: Stroke {}
    readonly property Icons icon: Icons {}
    readonly property Control control: Control {}
    readonly property Segment segment: Segment {}
    readonly property Equalizer eq: Equalizer {}
    readonly property Motion motion: Motion {}
    readonly property Shadows shadow: Shadows {}
    readonly property Notch notch: Notch {
        openR: theme.radius.box + theme.space.pad
        launchInner: theme.radius.inset(launchR, theme.space.pad)
        launchTextX: theme.control.lg + theme.space.sm
        pageH: 2 * theme.panel.tileH + theme.space.gap
        openH: 3 * theme.space.pad + theme.control.md + pageH
    }
    readonly property Panel panel: Panel {}
    readonly property Lock lock: Lock {}
}
