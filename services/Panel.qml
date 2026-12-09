pragma Singleton

import Quickshell

Singleton {
  property var active_section: ""

  function activatePanel(visible_name) {
    if (active_section == visible_name) {
      active_section = "";
    } else {
      active_section = visible_name
    }
  }
}

