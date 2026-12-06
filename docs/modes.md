# Modes and layouts: Mac mode, Normal mode, desktop mode

wasdjy has two **modes** (desktop profiles) and, inside each, a **layout per workspace**. Mac mode is a macOS-style desktop: top bar with a control center, Spotlight, floating windows with traffic-light buttons and a dock. Normal mode is the plain Quickshell bar and launcher, with tiling by default. You can switch modes any time, without logging out.

- [Open it](#open-it)
- [Normal mode vs Mac mode](#normal-mode-vs-mac-mode)
- [Light and dark in Mac mode](#light-and-dark-in-mac-mode-mac-light)
- [Layouts per workspace](#layouts-per-workspace)
- [Desktop mode: titlebars, minimize, snapping, dock](#desktop-mode-titlebars-minimize-snapping-dock)
- [The two bars](#the-two-bars)
- [Spotlight and the control center (Mac mode)](#spotlight-and-the-control-center-mac-mode)
- [Customize](#customize)
- [Related](#related)
- [If something doesn't work](#if-something-doesnt-work)

## Open it

**Super+Shift+T** opens the "Config" menu with *Mac mode* and *Normal mode* (the active one has a check mark). From a terminal:

```sh
wasdjy-config mac       # Mac mode (Mac light if the color theme is light)
wasdjy-config default   # Normal mode (also accepts "normal")
wasdjy-config           # list the profiles (* = active)
wasdjy-config --reapply # re-apply the current one
```

It applies in a couple of seconds: it reloads Hyprland, restarts Quickshell and rewrites the GTK, Qt and KDE icon and style settings. Apps that are already open pick up new icons and the Qt style when you reopen them.

## Normal mode vs Mac mode

![Normal mode with three tiled terminals and the top bar](../screenshots/mode-normal-tiling.png)

![Mac mode, dark: macshell top bar, floating windows and the dock](../screenshots/mode-mac-dark.png)

| | Mac mode (`mac`) | Normal mode (`default`) |
|---|---|---|
| Bar and notifications | macshell: macOS-style top bar, control center, notification center | Quickshell bar, notifications and notification center from this repo |
| System menu | "System" popup in the bar: Software Update…, Doctor…, Install apps…, Welcome…, Appearance Settings…, Power… | Super+M: Update, Doctor, Install apps, Style ›, Layout ›, Welcome, Power › |
| Super+Space | Spotlight: apps, calculator and files | App launcher |
| Super+M | Appearance Settings window | System menu |
| Super+Esc / Super+A | macshell power menu / macshell notification center | Power menu / notification center |
| Super+B | not bound (the bar belongs to macshell) | Show / hide the top bar |
| Windows | 2 px borders, 4 px corners, opaque; no shadow | 2 px borders, 4 px corners, opaque; default shadow |
| Titlebars (hyprbars) | macOS gray, Noto Sans, 32 px, buttons on the left | Theme colors, the chosen font (JetBrains Mono by default), 28 px, buttons on the right |
| Icons (GTK, Qt, Dolphin) | Sur-Transparente (Sur with a light theme), folders in the theme's color | Papirus-Dark (Papirus-Light with a light theme), folders in the theme's color |
| Qt apps (qt6ct) | Breeze, `mac-dark` colors, Noto Sans | Fusion, colors from the active theme |
| Workspaces | All floating (desktop mode) | The layout chosen in the Layout menu (tiling by default) |

Both modes share the color theme, desktop mode, the rest of the [keybindings](keybindings.md), the macOS cursor, keyd, and **Super+Shift+Space** for the Quickshell app launcher (so you still have it in Mac mode). In Mac mode the color theme doesn't recolor Qt apps or the titlebars (they keep the macOS gray); the Quickshell menus, OSD, polkit dialog and dock copy macshell's look.

### Light and dark in Mac mode (`mac-light`)

Light or dark is decided by the **color theme** (`"light": true` in its `theme.json`), not by the mode.

![Mac mode with a light theme](../screenshots/mode-mac-light.png)

- In Mac mode a light theme switches to the internal profile **`mac-light`**: light macshell and titlebars (fixed colors, those of `mac-claro-contraste`: graphite accent, whatever the light theme), Sur icons, light GTK (`adw-gtk3` + `prefer-light`, with a fixed light `gtk.css` that `wasdjy-theme` doesn't overwrite) and the `mac-light` Qt colors. A dark theme switches back to `mac`.
- `wasdjy-theme` does this switch when you change themes, and `wasdjy-config mac` with a light theme already saves `mac-light`.
- `wasdjy-config mac-light` forces it by hand, until the next theme change or `--reapply`.
- In Normal mode a light theme makes GTK light (`adw-gtk3` + `prefer-light`, with the theme's `gtk.css`) and uses Papirus-Light icons. Everything else already follows the theme's colors.

See [themes.md](themes.md) for choosing themes.

### Where the mode is stored, and macshell

The active profile is saved in `~/.local/state/desktop-profile` (`mac`, `mac-light` or `default`). `hypr/config/profile.lua` and `quickshell/shell.qml` read it. Without that file the default is `mac` if macshell is installed, otherwise `default`.

**macshell** is a standalone Quickshell config in `~/.config/quickshell/macshell/`, started with `qs -p`. Its icons are `Sur` and `Sur-Transparente` (in `~/.local/share/icons`), built on WhiteSur (`whitesur-icon-theme`). If `~/.config/quickshell/macshell/shell.qml` is missing, `mac` and `mac-light` behave exactly like `default`.

## Layouts per workspace

Every workspace has its own layout:

- **Tiling**: windows split the screen (Hyprland's dwindle layout).
- **Floating** (desktop mode): windows float, with titlebars, minimize and a dock.
- **Scrolling**: windows are columns on a horizontal strip (Hyprland's scrolling layout). On a scrolling workspace, Super+left/right moves the whole column.

**Super+Alt+D** cycles the current workspace: tiling → floating → scrolling → tiling.

![Layout menu: Tiling, Floating, Scrolling](../screenshots/layout-menu.png)

In **Normal mode**, **Super+M › Layout** sets the layout for every workspace at once (and drops any per-workspace exceptions). The choice is saved in `~/.local/state/desktop-layout-default`; tiling if missing. In **Mac mode** every numbered workspace starts floating, and Super+Alt+D changes one. Named workspaces (such as `gaming`) always start tiling.

Each mode remembers its own per-workspace exceptions (`~/.local/state/desktop-exceptions-mac` and `desktop-workspaces-default`), so switching modes keeps your choices; open windows adapt to the new mode. The resulting lists of floating and scrolling workspaces are written to `~/.local/state/desktop-workspaces` and `desktop-scrolling` for Quickshell. Any workspace in neither list is tiling.

The bar shows each workspace's layout: floating workspaces have their number inside a box, and in the Normal bar an icon after the workspaces shows the active one's layout. Moving a window to a tiling or scrolling workspace puts it back into tiling (windows that float because of a window rule stay floating).

## Desktop mode: titlebars, minimize, snapping, dock

Desktop mode is a floating workspace.

![Normal mode, desktop workspace: floating windows with titlebars and the dock](../screenshots/mode-normal-desktop.png)

- New windows open floating, centered, at 65% of the screen.
- **Titlebars** come from the `hyprbars` plugin and only appear on floating windows. Double-click one to toggle maximize.

  ![Normal mode titlebar: minimize, maximize and close on the right](../screenshots/titlebars-normal.png)

  ![Mac mode titlebar: close, minimize and maximize dots on the left](../screenshots/titlebars-mac.png)

  In Normal mode the buttons are on the right: minimize, maximize, close. In Mac mode they are the three dots on the left: close, minimize, maximize (the symbols show on hover).
- **Minimize** moves the window to a hidden workspace (`special:minimized`). Restore it from the dock.
- **Snapping**: drop a window against the left or right screen edge for half the screen, or against the top for maximize. Dragging a half-screen window away restores its size.
- **The dock**, like macOS's, shows on any desktop-mode workspace: pinned apps, then running apps (a dot below the ones with windows on this workspace), a separator and the minimized windows. Icons grow under the mouse.

  ![The dock in Mac mode](../screenshots/mac-dock.png)

  - Click a pinned app to launch it.
  - Click a running app to bring its window to the front. With several windows it cycles; on the active one it minimizes it.
  - Click a minimized window to restore it.
  - Right-click an icon for *Keep in Dock* or *Remove from Dock* (saved in `~/.local/state/dock-apps`).
  - It auto-hides (hover the bottom edge). Turn that off with *Dock auto-hide* in the Style menu (*Automatically hide and show the Dock* in Appearance Settings in Mac mode) and it stays shown; windows then leave its space.

The titlebars need the patched `hyprbars` plugin, packaged as `wasdjy-hyprbars` in the [wasdjy repo](install.md#the-wasdjy-repo) and rebuilt for each Hyprland version. The patches add the drag hooks used by snapping, the symbol on hover, resizing from the top edge, a separator line (for Increase contrast) and the square highlight behind a button. Without the plugin everything else still works, just without titlebars.

## The two bars

**Normal bar** (Quickshell, `~/.config/quickshell/Bar.qml`). Double-click an empty spot to give it a solid background. **Super+B** shows or hides it.

![Normal bar, left: workspaces, layout icon, power button, media](../screenshots/bar-normal-left.png)

- Left: workspaces 1-10 (click to go, wheel to move), the layout icon, the power button and the media player.

![Normal bar, center: clock](../screenshots/bar-normal-center.png)

- Center: clock and date. Hover for the calendar; scroll to change month.

![Normal bar, right: tray and status](../screenshots/bar-normal-right.png)

- Right: the app tray and the status island (network, Bluetooth, notifications and battery if you have one). Hover it to slide out the drawer: caffeine, increase contrast, audio and brightness.

**Mac bar** (macshell). Left: workspaces 1-5 (more appear as you use them) and the focused app's name in bold.

![Mac bar, left: workspaces and the focused app name](../screenshots/bar-mac-left.png)

![Mac bar, right: tray, status icons, control center, Spotlight, clock](../screenshots/bar-mac-right.png)

Right, from left to right: the app tray; Now Playing (only with a player: click pauses, wheel changes song); Keep Awake (only while active); System (memory, CPU temperature, power mode and the system actions); clipboard history; Bluetooth (right-click turns it on or off); Wi-Fi; brightness (laptops); sound (right-click mutes); battery (if any); control center; Spotlight; and the clock, which opens the notification center.

## Spotlight and the control center (Mac mode)

**Spotlight** is **Super+Space** in Mac mode (or `qs -p ~/.config/quickshell/macshell ipc call spotlight toggle`). It searches apps, does calculations (with `qalc`; Enter copies the result) and finds files in your home folder (with `fd`).

![Spotlight, dark](../screenshots/mac-spotlight.png)

![Spotlight, light](../screenshots/mac-spotlight-light.png)

The **control center** is the toggles icon in the bar. It holds Wi-Fi, Bluetooth, Do Not Disturb, Night Shift, Keep Awake, Increase Contrast, Display and Sound sliders, Now Playing and a link to *Appearance Settings…*.

![Mac mode control center](../screenshots/mac-control-center.png)

Super+Esc opens macshell's power menu, Super+A the notification center, Super+M the Appearance Settings window.

## Customize

- Mode: `wasdjy-config`, or Super+Shift+T. It survives updates (the profile is in `~/.local/state`).
- Layouts, dock pins and dock auto-hide are state files in `~/.local/state/` (named above); they are not overwritten by updates.
- Your own Hyprland changes (window rules, binds, bar tweaks) go in `~/.config/hypr/config/user.lua`. Edits to `desktopmode.lua`, `profile.lua` or the Quickshell files are overwritten by `wasdjy-update`. See [customizing.md](customizing.md#your-own-files-user).
- Code: [`desktopmode.lua`](../.config/hypr/config/desktopmode.lua), [`profile.lua`](../.config/hypr/config/profile.lua), [`Dock.qml`](../.config/quickshell/modules/Dock.qml), [`macshell/`](../.config/quickshell/macshell/), [`bin/wasdjy-config`](../bin/wasdjy-config).

## Related

[themes.md](themes.md) · [launcher.md](launcher.md) · [keybindings.md](keybindings.md) · [customizing.md](customizing.md) · [maintenance.md](maintenance.md)

## If something doesn't work

- **No titlebars**: the `wasdjy-hyprbars` plugin isn't loaded. Run `wasdjy-doctor` (see [maintenance.md](maintenance.md)) and `wasdjy-update`. Tiling windows never have titlebars.
- **Mac mode looks like Normal mode**: `~/.config/quickshell/macshell/shell.qml` is missing. Run `wasdjy-update`.
- **Old icons or Qt style after switching**: reopen the app.
- **Dock missing**: it only shows on floating (desktop-mode) workspaces. Press Super+Alt+D.
