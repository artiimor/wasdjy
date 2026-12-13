// What is left of the old Quickshell launcher (the launcher itself now lives in wasdjy-bar):
// just the helpers that the Welcome wizard still uses.
pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    readonly property string binDir: Quickshell.env("HOME") + "/.local/share/wasdjy/bin"

    // Non-empty lines of a command's output
    function lines(text) {
        return text.split("\n").filter(l => l);
    }

    // Tab-separated lines as objects with those keys ("cur" is "1" if current: true)
    function rows(text, keys) {
        return lines(text).map(l => {
            const v = l.split("\t");
            const row = {};
            keys.forEach((k, i) => row[k] = k === "cur" ? v[i] === "1" : v[i]);
            return row;
        });
    }
}
