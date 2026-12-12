// What is left of the Quickshell launcher after removing it (the launcher and its menus now
// live only in wasdjy-bar): just the helpers that the Dock and the Welcome wizard still use.
pragma Singleton

import QtQuick
import Quickshell
import qs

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

    // Launches a desktop entry. `float`: opens floating, centered, at 65% of the screen
    function launch(e, float) {
        const cmd = ["uwsm-app", "--", ...(e.runInTerminal ? ["ghostty", "-e", ...e.command] : e.command)];
        if (float) {
            const q = a => "'" + String(a).replace(/'/g, "'\\''") + "'";
            Hypr.dispatch(`hl.dsp.exec_cmd(${JSON.stringify(cmd.map(q).join(" "))}, { float = true, size = { "monitor_w*0.65", "monitor_h*0.65" }, center = true })`);
        } else {
            Quickshell.execDetached(cmd);
        }
    }
}
