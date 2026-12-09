pragma Singleton

import Quickshell
import Quickshell.Services.Pipewire

Singleton {
  property real volume: Pipewire.defaultAudioSink?.audio?.volume ?? 0

  PwObjectTracker {
    objects: [ Pipewire.defaultAudioSink ]
  }

  function setVolume(v) {
    const audio = Pipewire.defaultAudioSink?.audio
    audio.volume = v;
  }

  function getIcon() {
    if (Audio.volume == 0) return "\u{f0581}"
    if (Audio.volume <= 0.33) return "\u{f057f}"
    if (Audio.volume > 0.33 && Audio.volume <= 0.66) return "\u{f0580}"
    return "\u{f057e}"
  }
}
