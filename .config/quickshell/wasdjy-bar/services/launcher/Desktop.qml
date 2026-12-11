pragma Singleton

import Quickshell

Singleton {
  property string filter: ""
  property var apps: ScriptModel {
    values: DesktopEntries.applications.values.filter(entry => fuzzy(entry.name, filter))
  }

  // magic omg
  function fuzzy(entry, filter) {
    var hay = entry.toLowerCase(), i = 0, n = -1, l;
    filter = filter.toLowerCase();
    for (; l = filter[i++] ;) if (!~(n = hay.indexOf(l, n + 1))) return false;
    return true;
  }

  function runApp(app) {
    if (app.runInTerminal) {
      Quickshell.execDetached({
        command: ["ghostty", "-e"].concat(app.command),
        workingDirectory: app.workingDirectory
      })
    } else {
      app.execute();
    }
  }
}
