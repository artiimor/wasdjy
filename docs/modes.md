# Layouts: tiling, scrolling, desktop mode

Every workspace has its own **layout**. Tiling is the default.

- [Layouts per workspace](#layouts-per-workspace)
- [Desktop mode: titlebars](#desktop-mode-titlebars)
- [Light and dark](#light-and-dark)
- [Customize](#customize)
- [Related](#related)
- [If something doesn't work](#if-something-doesnt-work)

![Three tiled terminals](../screenshots/mode-normal-tiling.png)

## Layouts per workspace

Every workspace has its own layout:

- **Tiling**: windows split the screen (Hyprland's dwindle layout).
- **Floating** (desktop mode): windows float, with titlebars.
- **Scrolling**: windows are columns on a horizontal strip (Hyprland's scrolling layout). On a scrolling workspace, Super+left/right moves the whole column.

**Super+Alt+D** cycles the current workspace: tiling → floating → scrolling → tiling.

To set the layout of every workspace at once (this drops the per-workspace exceptions):

```sh
hyprctl dispatch "DesktopSetDefaultLayout('scrolling')"   # tiling, floating or scrolling
```

The choice is saved in `~/.local/state/desktop-layout-default`; tiling if missing. Named workspaces (such as `gaming`) always start tiling.

Per-workspace exceptions are saved in `~/.local/state/desktop-workspaces-default`.

Moving a window to a tiling or scrolling workspace puts it back into tiling (windows that float because of a window rule stay floating).

## Desktop mode: titlebars

Desktop mode is a floating workspace.

- New windows open floating, at a random place, taking a quarter of the usable area.
- **Titlebars** come from the `hyprbars` plugin and only appear on floating windows. Double-click one to toggle maximize.
  The buttons are on the right: maximize, close.

The titlebars need the official `hyprbars` plugin, built on your machine by `hyprpm` for the installed Hyprland version (`wasdjy-update` rebuilds it after an upgrade). Without the plugin everything else still works, just without titlebars.

## Light and dark

Light or dark is decided by the **color theme** (`"light": true` in its `theme.json`). A light theme makes GTK light (`adw-gtk3` + `prefer-light`, with the theme's `gtk.css`) and uses Papirus-Light icons; everything else already follows the theme's colors. `wasdjy-theme` does it when you change themes (it calls `wasdjy-config`, which you can also run by hand to re-apply it). See [themes.md](themes.md) for choosing themes.

## Customize

- Layouts are state files in `~/.local/state/` (named above); they are not overwritten by updates.
- Your own Hyprland changes (window rules, binds, titlebar tweaks) go in `~/.config/hypr/config/user.lua`. Edits to `layouts.lua` or the Quickshell files are overwritten by `wasdjy-update`. See [customizing.md](customizing.md#your-own-files-user).
- Code: [`layouts.lua`](../.config/hypr/config/layouts.lua), [`bin/wasdjy-config`](../bin/wasdjy-config).

## Related

[themes.md](themes.md) · [bar.md](bar.md) · [keybindings.md](keybindings.md) · [customizing.md](customizing.md) · [maintenance.md](maintenance.md)

## If something doesn't work

- **No titlebars**: the `hyprbars` plugin isn't loaded. Run `hyprpm update && hyprpm reload`, or `wasdjy-doctor` (see [maintenance.md](maintenance.md)). Tiling windows never have titlebars.
- **Old icons or Qt style after changing the theme**: reopen the app.
