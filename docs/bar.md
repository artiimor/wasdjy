# Bar, launcher and shell

One Quickshell process (`qs`) draws the whole interface. The bar, launcher, panels and notifications come from
[wasdjy-bar](https://github.com/artiimor/wasdjy-bar), a separate repo; this one adds the wallpaper, OSD, lock screen,
polkit dialog and battery warnings.

- [The bar](#the-bar)
- [App launcher](#app-launcher)
- [Panels](#panels)
- [OSD, lock screen, polkit, battery](#osd-lock-screen-polkit-battery)
- [Without a menu: from a terminal](#without-a-menu-from-a-terminal)
- [Web apps](#web-apps)
- [Working on the bar](#working-on-the-bar)
- [If something doesn't work](#if-something-doesnt-work)
- [Related](#related)

## The bar

Two floating pills at the top:

- **Left**: the workspaces of that monitor. Click one to go there.
- **Center**: battery (laptops), brightness, audio, clock, Bluetooth, Wi-Fi and notifications. The last icon switches
  the pill between this view and the music player (previous, play / pause, next, with a `cava` visualizer).

Clicking outside an open panel closes it.

## App launcher

**Super+Space**, or click the clock. Type part of a name, move with **Up / Down**, **Enter** or a click to open,
**Esc** to close. Terminal apps open in Ghostty.

## Panels

| Panel | Open it | What it does |
|---|---|---|
| Themes | **Super+T** | a card per theme; click to apply ([themes.md](themes.md)) |
| Audio | audio icon | volume slider |
| Brightness | brightness icon | brightness slider |
| Wi-Fi | network icon | on / off, scan, connect (asks for the password) |
| Bluetooth | Bluetooth icon | on / off, discover, connect or disconnect |
| Notifications | bell icon | list (click one to dismiss it) and a switch for the pop-ups (a new notification shows in the center pill for 5 s) |

The launcher and themes panels also open from a terminal: `qs ipc call panel toggle launcher` (or `themes`).

## OSD, lock screen, polkit, battery

![The volume OSD at the top right](../screenshots/osd-volume.png)

An OSD appears whenever the volume, the microphone or the brightness changes. The volume keys run `wpctl` (5% steps,
100% max); the brightness keys call `qs ipc call brightness up|down`, which does nothing without a backlight in
`/sys/class/backlight`.

**Super+Ctrl+L** locks (`loginctl lock-session`). `hypridle` also dims the screen at 2.5 min, locks at 5 min, turns the
screen off at 5.5 min and suspends at 15 min. The lock screen is a Wayland session lock checked with PAM. If Quickshell
isn't running, `hyprlock` is the fallback.

When something needs privileges (`pkexec`, mounting disks…), a dialog asks for the password: **Enter** authenticates,
**Esc** cancels.

On a laptop, a notification warns at 15% battery and a critical one at 5%, only while discharging.

## Without a menu: from a terminal

| What | Command |
|---|---|
| Update, check, restore an app's config | `wasdjy-update`, `wasdjy-doctor`, `wasdjy-refresh <app>` ([maintenance.md](maintenance.md)) |
| Optional apps | `wasdjy-apps` |
| Font, size, gaps, background | `wasdjy-font`, `wasdjy-gaps`, `wasdjy-background` ([themes.md](themes.md)) |
| Clipboard history | `cliphist list \| fzf \| cliphist decode \| wl-copy` |
| Keep the screen awake (toggle) | `qs ipc call idle toggle` |
| Night light off / warmer now | `hyprctl hyprsunset identity` / `hyprctl hyprsunset temperature 4000` |
| Suspend, restart, shut down, log out | `systemctl suspend`, `systemctl reboot`, `systemctl poweroff`, `uwsm stop` |

The night light follows the schedule in `~/.config/hypr/hyprsunset.conf`. *Update wasdjy* and *Check wasdjy* are also
entries in the app launcher.

## Web apps

Proton Mail, Calendar and Drive, WhatsApp and YouTube ship as Brave app windows (`.desktop` files in
`~/.local/share/applications`).

**Known broken:** the *Create webapp* and *Remove webapp* entries don't work. Their questions used the previous
launcher's menu mode, which no longer exists.

## Working on the bar

`install.sh` and `wasdjy-update` run `bin/wasdjy-bar-sync`, which clones or pulls the bar into
`~/.local/share/wasdjy-bar` and merges its files into `~/.config/quickshell` (its `shell.qml` becomes `Bar.qml`).
Edit it in the clone, run `wasdjy-bar-sync --no-pull` (Quickshell reloads on save), and commit there. Keep names in
`components/`, `services/` and `modules/` from clashing with the ones in this repo's `.config/quickshell`.

## If something doesn't work

- **No bar, launcher or wallpaper**: run `qs` in a terminal to see the errors, or `wasdjy-doctor`.
- **The bar is missing but the wallpaper is there**: the sync failed; run `wasdjy-bar-sync`.
- **Wi-Fi or Bluetooth panel is empty**: check that NetworkManager (`nmcli`) or BlueZ (`bluetoothctl`) is up.
- **The brightness icon or slider does nothing**: the bar only reads the `amdgpu_bl1` backlight; the brightness keys work
  with any panel.
- **No night light**: `hyprsunset` isn't running; it starts from `hypr/config/autostart.lua`.

## Related

[modes.md](modes.md) · [themes.md](themes.md) · [keybindings.md](keybindings.md) · [maintenance.md](maintenance.md) ·
[languages.md](languages.md) · [customizing.md](customizing.md) · [install.md](install.md)
