# Layouts: tiling, scrolling, desktop mode

Every workspace has its own **layout**. The desktop is a plain Quickshell bar and launcher, with tiling by default.

- [Layouts per workspace](#layouts-per-workspace)
- [Desktop mode: titlebars, minimize, snapping, dock](#desktop-mode-titlebars-minimize-snapping-dock)
- [The bar](#the-bar)
- [Light and dark](#light-and-dark)
- [Customize](#customize)
- [Related](#related)
- [If something doesn't work](#if-something-doesnt-work)

![Three tiled terminals and the top bar](../screenshots/mode-normal-tiling.png)

## Layouts per workspace

Every workspace has its own layout:

- **Tiling**: windows split the screen (Hyprland's dwindle layout).
- **Floating** (desktop mode): windows float, with titlebars, minimize and a dock.
- **Scrolling**: windows are columns on a horizontal strip (Hyprland's scrolling layout). On a scrolling workspace, Super+left/right moves the whole column.

**Super+Alt+D** cycles the current workspace: tiling → floating → scrolling → tiling.

![Layout menu: Tiling, Floating, Scrolling](../screenshots/layout-menu.png)

**Super+M › Layout** sets the layout for every workspace at once (and drops any per-workspace exceptions). The choice is saved in `~/.local/state/desktop-layout-default`; tiling if missing. Named workspaces (such as `gaming`) always start tiling.

Per-workspace exceptions are saved in `~/.local/state/desktop-workspaces-default`. The resulting lists of floating and scrolling workspaces are written to `~/.local/state/desktop-workspaces` and `desktop-scrolling` for Quickshell. Any workspace in neither list is tiling.

The bar shows each workspace's layout: floating workspaces have their number inside a box, and an icon after the workspaces shows the active one's layout. Moving a window to a tiling or scrolling workspace puts it back into tiling (windows that float because of a window rule stay floating).

## Desktop mode: titlebars, minimize, snapping, dock

Desktop mode is a floating workspace.

![Desktop workspace: floating windows with titlebars and the dock](../screenshots/mode-normal-desktop.png)

- New windows open floating, centered, at 65% of the screen.
- **Titlebars** come from the `hyprbars` plugin and only appear on floating windows. Double-click one to toggle maximize.

  ![Titlebar: minimize, maximize and close on the right](../screenshots/titlebars-normal.png)

  The buttons are on the right: minimize, maximize, close.
- **Minimize** moves the window to a hidden workspace (`special:minimized`). Restore it from the dock.
- **Snapping**: drop a window against the left or right screen edge for half the screen, or against the top for maximize. Dragging a half-screen window away restores its size.
- **The dock**, like macOS's, shows on any desktop-mode workspace: pinned apps, then running apps (a dot below the ones with windows on this workspace), a separator and the minimized windows. Icons grow under the mouse.

  - Click a pinned app to launch it.
  - Click a running app to bring its window to the front. With several windows it cycles; on the active one it minimizes it.
  - Click a minimized window to restore it.
  - Right-click an icon for *Keep in Dock* or *Remove from Dock* (saved in `~/.local/state/dock-apps`).
  - It auto-hides (hover the bottom edge). Turn that off with *Dock auto-hide* in the Style menu and it stays shown; windows then leave its space.

The titlebars need the patched `hyprbars` plugin, packaged as `wasdjy-hyprbars` in the [wasdjy repo](install.md#the-wasdjy-repo) and rebuilt for each Hyprland version. The patches add the drag hooks used by snapping, the symbol on hover, resizing from the top edge and the square highlight behind a button. Without the plugin everything else still works, just without titlebars.

## The bar

Quickshell bar. Double-click an empty spot to give it a solid background. **Super+B** shows or hides it.

![Bar, left: workspaces, layout icon, power button, media](../screenshots/bar-normal-left.png)

- Left: workspaces 1-10 (click to go, wheel to move), the layout icon, the power button and the media player.

![Bar, center: clock](../screenshots/bar-normal-center.png)

- Center: clock and date. Hover for the calendar; scroll to change month.

![Bar, right: tray and status](../screenshots/bar-normal-right.png)

- Right: the app tray and the status island (network, Bluetooth, notifications and battery if you have one). Hover it to slide out the drawer: caffeine, audio and brightness.

## Light and dark

Light or dark is decided by the **color theme** (`"light": true` in its `theme.json`). A light theme makes GTK light (`adw-gtk3` + `prefer-light`, with the theme's `gtk.css`) and uses Papirus-Light icons; everything else already follows the theme's colors. `wasdjy-theme` does it when you change themes (it calls `wasdjy-config`, which you can also run by hand to re-apply it). See [themes.md](themes.md) for choosing themes.

## Customize

- Layouts, dock pins and dock auto-hide are state files in `~/.local/state/` (named above); they are not overwritten by updates.
- Your own Hyprland changes (window rules, binds, bar tweaks) go in `~/.config/hypr/config/user.lua`. Edits to `desktopmode.lua` or the Quickshell files are overwritten by `wasdjy-update`. See [customizing.md](customizing.md#your-own-files-user).
- Code: [`desktopmode.lua`](../.config/hypr/config/desktopmode.lua), [`Dock.qml`](../.config/quickshell/modules/Dock.qml), [`bin/wasdjy-config`](../bin/wasdjy-config).

## Related

[themes.md](themes.md) · [launcher.md](launcher.md) · [keybindings.md](keybindings.md) · [customizing.md](customizing.md) · [maintenance.md](maintenance.md)

## If something doesn't work

- **No titlebars**: the `wasdjy-hyprbars` plugin isn't loaded. Run `wasdjy-doctor` (see [maintenance.md](maintenance.md)) and `wasdjy-update`. Tiling windows never have titlebars.
- **Old icons or Qt style after changing the theme**: reopen the app.
- **Dock missing**: it only shows on floating (desktop-mode) workspaces. Press Super+Alt+D.
