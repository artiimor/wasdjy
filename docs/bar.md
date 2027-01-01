# Bar and shell

One [Quickshell](https://quickshell.org) process (`qs`) draws the bar, dock, launcher, panels, notifications,
wallpaper and lock screen. It all comes from [wasdjy-bar](https://github.com/artiimor/wasdjy-bar), a separate repo.

## The bar

| Where | What |
|---|---|
| Top left | Workspaces of that monitor. Click one to go there. |
| Center | A pill with the clock. It turns into whatever you open: launcher, themes, power menu, files, music or a new notification. |
| Top right | System tray (behind an arrow), battery (laptops), brightness, audio, Bluetooth, Wi-Fi and notifications. |
| Bottom | Dock with the apps of the current workspace. It appears when the pointer touches the edge. |

The button next to the clock switches between the clock and the music player (previous, play/pause, next and a
visualizer).

## Launcher

Press **Super+Space** or click the clock. Type part of a name, move with **Up / Down**, open with **Enter** or a
click, close with **Esc**. Terminal apps open in Ghostty.

## Panels

| Panel | Open it | What it does |
|---|---|---|
| Themes | **Super+T** | Pick a [color theme](themes.md). |
| Power menu | **Super+Escape** | Lock, suspend, restart, turn off, close session. |
| Files | **Super+F** | [yazi](https://yazi-rs.github.io) inside the center pill. It closes when you quit yazi. |
| Audio | Audio icon | Volume of the default output. The arrow lists all outputs, to pick one or set its volume. |
| Brightness | Brightness icon | Brightness, night light on/off and temperature. |
| Wi-Fi | Network icon | On/off, scan, connect, disconnect, forget. |
| Bluetooth | Bluetooth icon | On/off, scan, pair, connect, disconnect, forget. |
| Notifications | Bell icon | History (click to dismiss) and a switch for pop-ups. |

Panels also open from a terminal: `qs ipc call panel toggle <name>`, with `launcher`, `themes`, `powermenu`,
`yazi`, `audio`, `bright`, `wifi`, `bluetooth` or `notification`.

When the volume or brightness changes, the matching panel shows for a moment.

The file panel is a terminal inside the bar. It uses the colors of the active theme
([details](themes.md#what-changes-and-when)).

## Lock screen

**Super+Ctrl+L** locks the session. The lock screen shows the theme's wallpaper, the time, the date and a password
field. If Quickshell is not running, `hyprlock` is used instead. The idle times are in
[Hyprland](hyprland.md#idle-and-night-light).

Programs that need privileges (`pkexec`, mounting disks) get a password dialog from `hyprpolkitagent`.

## Commands without a menu

| What | Command |
|---|---|
| Change background | `wasdjy-background` ([Themes](themes.md#backgrounds)) |
| Clipboard history | `cliphist list \| fzf \| cliphist decode \| wl-copy` |
| Night light off / warmer now | `hyprctl hyprsunset identity` / `hyprctl hyprsunset temperature 4000` |
| Update and check | `wasdjy-update`, `wasdjy-doctor` ([Maintenance](maintenance.md)) |

*Update wasdjy* and *Check wasdjy* are also in the launcher.

## Web apps

Proton Mail, Proton Calendar, Proton Drive, WhatsApp and YouTube ship as Brave app windows
(`~/.local/share/applications`).

## Working on the bar

`install.sh` and `wasdjy-update` run `wasdjy-bar-sync`. It clones or pulls the bar into `~/.local/share/wasdjy-bar`
and copies it to `~/.config/quickshell`.

To change it, edit the clone, run `wasdjy-bar-sync --no-pull` (Quickshell reloads on save) and commit there. Edits
made directly in `~/.config/quickshell` are lost on the next update.

Some texts of the bar (panel titles, lock screen) are in Spanish.

## Troubleshooting

| Problem | What to do |
|---|---|
| No bar, launcher or wallpaper | Run `qs` in a terminal to read the errors, or `wasdjy-doctor`. If the bar was never downloaded, run `wasdjy-bar-sync`. |
| Wi-Fi or Bluetooth panel is empty | Check that NetworkManager (`nmcli`) and BlueZ (`bluetoothctl`) are running. |
| The brightness slider shows nothing | The bar only reads the `amdgpu_bl1` backlight. The brightness keys work with any panel. |
| No night light | Check that `hyprsunset` is running. |
