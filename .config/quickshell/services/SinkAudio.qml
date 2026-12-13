// Default audio output: volume, mute and icon, for the OSD. With no output, everything
// stays at zero.
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property real volume: sink?.audio?.volume ?? 0   // 1 = 100 % (can go above 1)
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property string icon: muted ? "󰝟" : ["󰕿", "󰖀", "󰕾"][Math.min(2, Math.floor(volume * 3))]

    // Without this Pipewire doesn't fill sink.audio
    PwObjectTracker { objects: [root.sink] }
}
