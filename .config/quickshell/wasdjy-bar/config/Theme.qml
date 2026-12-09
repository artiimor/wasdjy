pragma Singleton

import Quickshell
import Quickshell.Io

Singleton {
  id: root
  property var ui: ({})
 
  FileView {
    id: themeFile
    path: Quickshell.env("HOME") + "/.config/themes/current/theme.json"
    blockLoading: true
    onLoaded: {
      try {
        const t = JSON.parse(text());
        root.ui = t.ui ?? {};
      } catch (e) {
        console.warn("Theme: theme.json no válido:", e);
      }
    }
  }

  IpcHandler {
    target: "theme"
    function reload(): void { themeFile.reload() }
  }
}
