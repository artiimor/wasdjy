import Quickshell
import Quickshell.Io

// Non-empty lines of a ~/.local/state file, kept up to date (empty while it doesn't exist).
FileView {
    id: f
    required property string name
    property var lines: []
    path: Quickshell.env("HOME") + "/.local/state/" + name
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: f.lines = text().split("\n").filter(l => l !== "")
    onLoadFailed: f.lines = []
}
