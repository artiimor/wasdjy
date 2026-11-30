// Layout of each workspace (managed by config/desktopmode.lua in Hyprland): desktop mode
// (floating; in the mac profiles all numbered ones) and scrolling, the rest tiling.
// Used by the dock, the bar numbers and the layout icon.
pragma Singleton

import Quickshell
import qs.components

Singleton {
    id: root

    // Workspace names, one per line in each file
    readonly property list<string> workspaces: floatingFile.lines
    readonly property list<string> scrolling: scrollingFile.lines

    function layoutOf(name) {
        return workspaces.includes(name) ? "floating" : scrolling.includes(name) ? "scrolling" : "tiling";
    }

    StateList { id: floatingFile; name: "desktop-workspaces" }
    StateList { id: scrollingFile; name: "desktop-scrolling" }
}
