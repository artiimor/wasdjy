pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris

Singleton {
  property var playingPlayers: Mpris.players.values.filter(d => d.isPlaying) ?? []

  function displayName(display) {
    return display.trackTitle + " | " + display.trackArtist
  }
}

