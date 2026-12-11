pragma Singleton

import Quickshell
import Quickshell.Io

Singleton {
  property var active_section: "shell"

  function activatePanel(visible_name) {
    if (active_section == visible_name) {
      active_section = "shell";
    } else {
      active_section = visible_name
    }
  }

  IpcHandler {
    target: "panel"
    function toggle(name: string): void { activatePanel(name) }
  }
}

