pragma Singleton

import Quickshell
import Quickshell.Io
import qs.services

Singleton {
  id: root
  property int space: 12
  property var values: null

  Process {
    command: ["cava", "-p", Quickshell.env("HOME") + "/.config/cava/wasdjy"]
    running: Panel.activeMode == "music"

    stdout: SplitParser {
      onRead: data => root.values = data.split(";")
    }
  }
}
