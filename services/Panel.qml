pragma Singleton

import Quickshell

Singleton {
  property var active_section: "shell"

  function activatePanel(visible_name) {
    if (active_section == visible_name) {
      active_section = "shell";
    } else {
      active_section = visible_name
    }
  }
}

