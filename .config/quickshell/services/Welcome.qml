// Welcome wizard (modules/WelcomeWindow.qml): shown by itself the first time qs starts
// (while ~/.local/state/wasdjy/welcome doesn't exist; `wasdjy-welcome done` creates it).
// Reopened from the system menu or with `qs ipc call welcome open`.
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs

Singleton {
    id: root

    property bool open: false
    property bool firstRun: false  // the marker is missing

    FileView {
        path: Quickshell.env("HOME") + "/.local/state/wasdjy/welcome"
        printErrors: false
        onLoadFailed: root.firstRun = true
    }
    // Waits for the profile, like the bar: in Mac Mode the root qs also runs
    readonly property bool autoOpen: firstRun && Theme.profileReady
    onAutoOpenChanged: if (autoOpen) open = true

    IpcHandler {
        target: "welcome"
        function open(): void { root.open = true; }
    }
}
