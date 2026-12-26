pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool canRecord: false
    readonly property bool recording: recorder.running
    property int elapsed: 0
    readonly property string color: StateService.pickedColor

    function screenshot(): void {
        Quickshell.execDetached(["niri", "msg", "action", "screenshot-screen"]);
    }

    function area(): void {
        Quickshell.execDetached(["niri", "msg", "action", "screenshot"]);
    }

    function toggleRecording(output: string): void {
        if (root.recording) {
            recorder.signal(2);
            return;
        }
        root.elapsed = 0;
        recorder.command = ["setpriv", "--pdeathsig", "INT", "bash", "-c", "mkdir -p \"$1\" || exit 1; sink=$(pactl get-default-sink 2>/dev/null); exec wf-recorder ${2:+-o \"$2\"} ${sink:+--audio=\"$sink.monitor\"} -f \"$1/Recording_$(date +%F_%H-%M-%S).mp4\"", "costasiella", Quickshell.env("HOME") + "/Videos", output];
        recorder.running = true;
    }

    function pick(): void {
        picker.running = true;
    }

    function clock(s: int): string {
        const m = Math.floor(s / 60);
        return String(m).padStart(2, "0") + ":" + String(s % 60).padStart(2, "0");
    }

    Process {
        id: recorder
    }

    Timer {
        interval: 1000
        running: root.recording
        repeat: true
        onTriggered: root.elapsed++
    }

    Process {
        id: picker
        command: ["niri", "msg", "--json", "pick-color"]
        stdout: StdioCollector {
            onStreamFinished: {
                let picked = null;
                try {
                    picked = JSON.parse(text);
                } catch (e) {}
                if (!picked?.rgb)
                    return;
                const hex = "#" + picked.rgb.map(c => Math.round(c * 255).toString(16).padStart(2, "0")).join("").toUpperCase();
                StateService.pickedColor = hex;
                Quickshell.execDetached(["wl-copy", hex]);
            }
        }
    }

    Process {
        running: true
        command: ["bash", "-c", "command -v wf-recorder"]
        stdout: StdioCollector {
            onStreamFinished: root.canRecord = text.trim() !== ""
        }
    }
}
