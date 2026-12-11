pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris

Singleton {
  property var playingPlayers: filterPlayeByState(MprisPlaybackState.Playing)
  property var pausedPlayers: filterPlayeByState(MprisPlaybackState.Paused)
  readonly property var activePlayer: getFirstUsablePlayer()


  function displayName(display) {
    return display.trackTitle + " | " + display.trackArtist;
  }

  function filterPlayeByState(state) {
    return Mpris.players.values.filter(d => d.playbackState === state) ?? [];
  }

  function getFirstUsablePlayer() {
    if (playingPlayers.length === 0 && stoppedPlayers.length === 0) {
      return null;
    }
    if (playingPlayers.length === 0) {
      return stoppedPlayers[0];
    }
    return playingPlayers[0]
  }
}
