# Layouts and title bars

Every workspace has its own layout. Floating (desktop mode) is the default.

![Three tiled terminals](../screenshots/mode-normal-tiling.png)

## Layouts

| Layout | Windows | Title bars |
|---|---|---|
| **Floating** (default) | Float freely, as on a classic desktop | Yes |
| **Scrolling** | Columns on a horizontal strip (Hyprland's scrolling layout) | No |
| **Tiling** | Split the screen (Hyprland's dwindle layout) | No |

**Super+Alt+D** cycles the current workspace: floating → scrolling → tiling → floating.

To set the default for every workspace (this drops the per-workspace choices):

```sh
hyprctl dispatch "DesktopSetDefaultLayout('scrolling')"   # tiling, floating or scrolling
```

- Named workspaces, such as `gaming`, start tiling.
- Moving a window to a tiling or scrolling workspace tiles it. Windows that float because of a
  [window rule](hyprland.md#window-rules) stay floating.
- The choices survive restarts and updates. They are stored in `~/.local/state/`
  (`desktop-layout-default` and `desktop-workspaces-default`).

## Floating windows

- A window that becomes floating takes 60% x 70% of the free area, centered. Each further one is shifted a step
  down and right; after five it starts over at the center.
- A window dragged with the mouse snaps to other windows and to the screen edges.
- Clicking a window raises it. Moving the pointer over it only focuses it.

## Scrolling

- The first window of a workspace takes the full width, the next ones half.
- **Super+Shift+H / L** swaps columns.

## Title bars

The title bar comes from the official [`hyprbars`](https://github.com/hyprwm/hyprland-plugins) plugin. It has a
centered title and two buttons on the right: maximize and close. Double-click it to toggle maximize.

Browsers and GTK apps (Firefox, LibreWolf, Brave, Files, Text Editor, Calculator) keep their own header instead.

`hyprpm` builds the plugin on your machine for the installed Hyprland version. `install.sh` does it first and
`wasdjy-update` rebuilds it after a Hyprland upgrade. Without the plugin everything works, just without title bars.

The first build needs a running Hyprland: after installing from the ISO or a TTY, log in and run `wasdjy-update`.

By hand:

```sh
hyprpm update
hyprpm add https://github.com/hyprwm/hyprland-plugins
hyprpm enable hyprbars
hyprpm reload
```

## Customize

Put your changes in `~/.config/hypr/config/user.lua` ([Customizing](customizing.md#your-own-files)). For example, to
remove the title bar from one app:

```lua
hl.window_rule({ match = { class = "^(mpv)$" }, ["hyprbars:no_bar"] = true })
```

The defaults are in [`layouts.lua`](../.config/hypr/config/layouts.lua) and
[`hyprbars.lua`](../.config/hypr/config/hyprbars.lua). The title bar height is `TITLEBAR` in
[`util.lua`](../.config/hypr/config/util.lua).

## Troubleshooting

| Problem | What to do |
|---|---|
| No title bars | Check that `hyprpm list` shows `hyprbars` enabled, then run `hyprpm update && hyprpm reload`. See also `hyprctl configerrors`. |
| A tiled window has no title bar | Expected: only floating windows have one. |
