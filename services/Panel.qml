pragma Singleton

import Quickshell
import Quickshell.Io

Singleton {
  property var active_section: "shell"
  property var idleIndex: 0
  property var idleModes: ["shell", "music"]
  property var activeMode: idleModes[idleIndex]


  function activatePanel(visible_name) {
    if (active_section == visible_name) {
      active_section = activeMode;
    } else {
      active_section = visible_name
    }
  }

  function panelActiveSectionIsInIdleMode() {
    return idleModes.includes(active_section)
  }

  function nextActiveMode() {
    if (idleIndex == idleModes.length - 1) {
      idleIndex = 0;
      return ;
    }

    idleIndex += 1;
  }

  IpcHandler {
    target: "panel"
    function toggle(name: string): void { activatePanel(name) }
  }
}

