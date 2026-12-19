pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource

    readonly property bool hasSink: !!sink?.audio
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? false

    readonly property bool hasMic: !!source?.audio
    readonly property bool micMuted: source?.audio?.muted ?? false

    readonly property var outputs: Pipewire.nodes.values.filter(n => n.audio && n.isSink && !n.isStream)
    readonly property var inputs: Pipewire.nodes.values.filter(n => n.audio && !n.isSink && !n.isStream)

    function label(node: PwNode): string {
        return node.description || node.nickname || node.name;
    }

    function setDefault(node: PwNode): void {
        if (node.isSink)
            Pipewire.preferredDefaultAudioSink = node;
        else
            Pipewire.preferredDefaultAudioSource = node;
    }

    function setVolume(v: real): void {
        if (!root.hasSink)
            return;
        if (v > 0 && root.muted)
            root.sink.audio.muted = false;
        root.sink.audio.volume = Math.max(0, Math.min(1, v));
    }

    function toggleMute(): void {
        if (root.hasSink)
            root.sink.audio.muted = !root.muted;
    }

    function toggleMic(): void {
        if (root.hasMic)
            root.source.audio.muted = !root.micMuted;
    }

    PwObjectTracker {
        objects: [root.sink, root.source]
    }
}
