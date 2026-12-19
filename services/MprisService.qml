pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Singleton {
    id: root

    property MprisPlayer lastActive: null
    readonly property var players: Mpris.players.values
    readonly property MprisPlayer player: {
        if (!players.length)
            return null;
        if (lastActive && players.includes(lastActive) && lastActive.isPlaying)
            return lastActive;
        return players.find(p => p.isPlaying) ?? (players.includes(lastActive) ? lastActive : players[0]);
    }

    readonly property bool hasPlayer: player !== null
    readonly property bool isPlaying: player?.isPlaying ?? false
    readonly property string identity: player?.identity ?? ""
    readonly property string title: player?.trackTitle || identity
    readonly property string artist: player?.trackArtist ?? ""
    readonly property string album: player?.trackAlbum ?? ""
    readonly property string artUrl: player?.trackArtUrl ?? ""

    readonly property bool canPrev: player?.canGoPrevious ?? false
    readonly property bool canNext: player?.canGoNext ?? false
    readonly property bool canToggle: player?.canTogglePlaying ?? false
    readonly property bool canSeek: (player?.canSeek ?? false) && (player?.positionSupported ?? false) && length > 0
    readonly property bool shuffleSupported: player?.shuffleSupported ?? false
    readonly property bool shuffle: player?.shuffle ?? false
    readonly property bool loopSupported: player?.loopSupported ?? false
    readonly property bool looping: (player?.loopState ?? MprisLoopState.None) !== MprisLoopState.None

    readonly property real position: player?.position ?? 0
    readonly property real length: player?.length ?? 0

    function toggle(): void {
        if (root.canToggle)
            root.player.togglePlaying();
    }

    function next(): void {
        if (root.canNext)
            root.player.next();
    }

    function prev(): void {
        if (root.canPrev)
            root.player.previous();
    }

    function seek(ratio: real): void {
        if (!root.canSeek)
            return;
        root.player.position = Math.max(0, Math.min(1, ratio)) * root.length;
        root.player.positionChanged();
    }

    function toggleShuffle(): void {
        if (root.shuffleSupported)
            root.player.shuffle = !root.player.shuffle;
    }

    function toggleLoop(): void {
        if (root.loopSupported)
            root.player.loopState = root.looping ? MprisLoopState.None : MprisLoopState.Playlist;
    }

    Timer {
        interval: 1000
        repeat: true
        running: root.isPlaying
        onTriggered: root.player.positionChanged()
    }

    Instantiator {
        model: Mpris.players

        Connections {
            required property MprisPlayer modelData
            target: modelData

            function onIsPlayingChanged() {
                if (modelData.isPlaying)
                    root.lastActive = modelData;
            }
        }
    }
}
