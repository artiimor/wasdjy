pragma Singleton

import Quickshell
import Quickshell.Io

Singleton {
  property var activeSection: "shell"
  property var idleIndex: 0
  property var idleModes: ["shell", "music"]
  property var activeMode: idleModes[idleIndex]
  property var temporalBackupMode: ""
  property int globalRadius: 5


  function activatePanel(visible_name) {
    if (activeSection == visible_name) {
      activeSection = activeMode;
    } else {
      activeSection = visible_name
    }
  }

  function panelActiveSectionIsInIdleMode() {
    return idleModes.includes(activeSection)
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

