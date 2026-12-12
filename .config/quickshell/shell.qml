// Entry point. `qs` loads this file (~/.config/quickshell/shell.qml)
// and reloads by itself when any .qml in this folder is saved.
//
// Structure:
//   Theme.qml     colors and sizes (the first thing to touch)
//   modules/      windows and islands (launcher, OSD, lock...)
//   components/   reusable pieces (island, icon with tooltip, drawer)
//   services/     shared data (memory, brightness, night light...)
//   scripts/      shell scripts used by the modules

import QtQuick
import Quickshell
import qs.modules
import qs.services

ShellRoot {
    id: root

    // Notifications come from wasdjy-bar (default profile) or macshell (Mac Mode):
    // nothing here may start a notification server.

    // Create the Idle singleton now (caffeine): without its own bar (Mac Mode) nothing else would
    // use it and its IPC (`qs ipc call idle toggle`, the macshell button) wouldn't exist
    readonly property bool idleInhibited: Idle.inhibited
    // Same with Battery, which is what warns about low battery
    readonly property bool batteryPresent: Battery.present

    // The bar (wasdjy-bar, its own repo merged here by bin/wasdjy-bar-sync as Bar.qml).
    // LazyLoader so a missing Bar.qml (sync failed) doesn't stop the rest of the shell
    LazyLoader { active: true; source: "Bar.qml" }

    // Desktop-mode dock (only on floating workspaces)
    Dock {}

    // Wallpaper (on every screen)
    Wallpaper {}

    // These only go on the focused screen
    Osd {}
    PolkitDialog {}

    // First-start wizard (and from the system menu): nothing loaded while closed
    LazyLoader { active: Welcome.open; WelcomeWindow {} }

    // Lock screen (on all of them, only while locked)
    LockScreen {}
}
