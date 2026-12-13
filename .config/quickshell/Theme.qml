// Colors of the active theme: read from ~/.config/themes/current/theme.json
// ("ui" section). Change theme: Super+Ctrl+T or `wasdjy-theme <theme>`,
// which notifies with `qs ipc call theme reload` and everything is recolored at once.
// The fallback values below are Miami night's.
// Used from any file as Theme.accent, Theme.radius...
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

Singleton {
    id: root

    // "ui" section of the active theme's theme.json
    property var ui: ({})
    // "light": true in theme.json: light theme (e.g. primary buttons)
    property bool themeLight: false

    FileView {
        id: themeFile
        path: Quickshell.env("HOME") + "/.config/themes/current/theme.json"
        blockLoading: true
        onLoaded: {
            try {
                const t = JSON.parse(text());
                root.ui = t.ui ?? {};
                root.themeLight = !!t.light;
            } catch (e) {
                console.warn("Theme: theme.json no válido:", e);
            }
        }
    }

    IpcHandler {
        target: "theme"
        function reload(): void {
            themeFile.reload();
            backgroundProc.running = true;
        }
    }

    // The same color with another opacity: Theme.withAlpha(Theme.fg, 0.5)
    function withAlpha(c: color, a: real): color {
        return Qt.rgba(c.r, c.g, c.b, a);
    }

    // One wheel step on a 0 to 1 bar (d: +0.05 per step up).
    // Volume can go above 1 (Pipewire allows it): above that, raising does
    // nothing and lowering subtracts d without jumping to 1
    function wheelStep(v: real, d: real): real {
        return d > 0 ? (v < 1 ? Math.min(1, v + d) : v) : Math.max(0, v + d);
    }

    // The focused screen (for windows that only show on one)
    readonly property ShellScreen focusedScreen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name)
        ?? Quickshell.screens[0]

    readonly property color bgSolid: ui.bg ?? "#0d0b12"
    readonly property color surface: ui.surface ?? "#1c1826"
    readonly property color fg: ui.fg ?? "#f0eff1"
    readonly property color muted: ui.muted ?? "#5d6088"
    readonly property color accent: ui.accent ?? "#848bbd"
    readonly property color accentDim: ui.accentDim ?? "#6b6789" // for borders and gradients
    // Text and symbols on the selected row / primary button
    readonly property color onAccent: bgSolid
    // Border of windows and popups (OSD, polkit...): the strong high-contrast one
    readonly property color frame: withAlpha(fg, 0.75)
    readonly property color red: ui.red ?? "#fe4450"
    readonly property color yellow: ui.yellow ?? "#fede5d"

    // Thin border
    readonly property color borderBase: ui.border ?? "#b893ce"
    readonly property color border: withAlpha(borderBase, 0.25)

    readonly property string font: "Inter"
    readonly property int fontSize: 13

    readonly property int gap: 8      // spacing and screen margin
    readonly property int radius: 10

    // Wallpaper (also used, sharp and barely darkened, on the lock screen)
    readonly property string wallpaper: "file://" + Quickshell.env("HOME") + "/.config/backgrounds/wallpaper.jpg"
    // Desktop only: the theme's background (Super+Ctrl+B, wasdjy-background);
    // by default the meadow with all the pepes in color
    property string desktopWallpaper: "file://" + Quickshell.env("HOME") + "/.config/backgrounds/wallpaper-desktop.jpg"
    Process {
        id: backgroundProc
        command: [Quickshell.env("HOME") + "/.local/share/wasdjy/bin/wasdjy-background", "--path"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: if (text.trim()) root.desktopWallpaper = "file://" + text.trim()
        }
    }

    readonly property int anim: 250   // animation duration (ms)
}
