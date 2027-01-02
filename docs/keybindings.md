# Keybindings

Every shortcut is listed in [`binds.txt`](../.config/hypr/binds.txt) (their actions are in
[`binds.lua`](../.config/hypr/config/binds.lua)); gestures come from
[`inputs.lua`](../.config/hypr/config/inputs.lua). Add your own in `~/.config/hypr/config/user.lua`
([Customizing](customizing.md)).

"Super" is whatever key Hyprland receives as Super. With the bundled keyd config it's the physical
left **Alt** key ([below](#keyboard-remapping-keyd)).

## Apps and panels

| Keys | Action |
|---|---|
| Super+Space | [App launcher](bar.md#launcher) |
| Super+T | [Theme picker](themes.md) |
| Super+Escape | Power menu |
| Super+F | File manager in the bar (yazi) |
| Super+Shift+F | File manager (Dolphin) |
| Super+Enter | Terminal (Ghostty) |
| Super+Ctrl+T | Text editor (GNOME Text Editor) |
| Super+Shift+C / XF86Calculator | Calculator (GNOME Calculator) |
| Ctrl+Shift+Esc | System monitor (btop in a terminal) |
| Super+Ctrl+Shift+B | Next background |
| Super+Shift+P | Screenshot of a region, saved in `Pictures/Screenshots` and copied |
| Super+Ctrl+L | Lock screen |
| Super+Alt+S | [Keyboard sounds](../CREDITS.md#keyboard-sounds) on / off |
| Super+Alt+N | Next keyboard switch sound |

The default apps are set in `~/.config/hypr/config/variables.lua`. What has no shortcut is in
[Bar and shell](bar.md#commands-without-a-menu).

## Windows

| Keys | Action |
|---|---|
| Super+W | Close window |
| Super+Shift+Esc | Kill a window (click it) |
| Super+H / J / K / L | Move focus left / down / up / right (a floating window is raised) |
| Super+Shift+H / J / K / L | Move window left / down / up / right (scrolling: left / right swap columns) |
| Super+Alt+H / J / K / L | Resize window: narrower / taller / shorter / wider (50 px, hold to repeat) |
| Super+D | Toggle floating / tiling |
| Super+Shift+M | Maximize (toggle) |
| Super+Ctrl+J | Toggle split direction |
| Super+Alt+D | Cycle this workspace's layout: [floating](layouts.md) → scrolling → tiling |
| Alt+Tab | Next window (brings it to the front) |
| Super+Left drag | Move window |
| Super+Right drag | Resize window |
| Super+C / Super+V / Super+X | Copy / paste / cut in any app (sent as Ctrl+Insert / Shift+Insert / Ctrl+X) |
| Super+Plus / Super+Minus (also keypad + / −) | Zoom in / out (1x to 3x, hold to repeat) |

## Workspaces and monitors

| Keys | Action |
|---|---|
| Super+1 … 0 | Go to workspace 1–10 of the current monitor |
| Super+Shift+1 … 0 | Move window to that workspace and follow it |
| Super+Shift+Alt+1 … 0 | Move window to that workspace without following |
| Super+Alt+1 … 0 | Go to workspace 11–20 (e.g. left over from a disconnected monitor), only if it has windows |
| Super+Scroll (Super+Ctrl+Scroll reversed) | Previous / next workspace |
| Super+Tab | Focus the next monitor |
| Super+Shift+Tab | Move window to the other monitor's active workspace |
| Super+S | Show / hide the scratchpad |
| Super+Shift+S | Send window to the scratchpad |

Each monitor has its own workspaces: monitor 0 uses 1–10, monitor 1 uses 11–20, and so on. A workspace that lives
on another monitor is brought to the current one. Number keys are bound by keycode, so they also work on AZERTY layouts.

## Hardware keys, gestures and mouse

| Input | Action |
|---|---|
| Volume up / down / mute, mic mute | `wpctl` (volume capped at 100%; the bar shows volume changes, not mute); also on the lock screen |
| Play / pause / next / previous | `playerctl` |
| Brightness up / down | `brightnessctl` (the panel in `/sys/class/backlight`, does nothing on desktops without one) |
| 4-finger horizontal swipe | Switch workspace |
| 3-finger swipe down | Close window |
| 3-finger swipe up | Fullscreen |
| 3-finger swipe left | Toggle floating |

In floating workspaces, clicking a window raises it and double-clicking the
title bar toggles maximize ([Layouts](layouts.md)).

Idle times are in [Hyprland](hyprland.md#idle-and-night-light).

## Keyboard remapping (keyd)

[`system/etc/keyd/thinkpad.conf`](../system/etc/keyd/thinkpad.conf) applies **only to the ThinkPad internal
keyboard** (keyd id `0001:0001`) and:

- swaps **left Alt** and **left Super**, so the key next to the space bar acts as Super;
- turns **Caps Lock** into **Control**.

In addition, when Hyprland starts [`keyd.lua`](../.config/hypr/config/keyd.lua) runs `keyd bind reset …`, but only
if `keyd` is installed and `/etc/keyd/thinkpad.conf` exists (i.e. you chose keyd in the installer). It re-applies the
same Alt/Super swap at runtime, resets some Alt-layer keys to their plain behavior (left over from a Mac-style keyd
layout), and leaves an HHKB keyboard unswapped (that part uses aliases from a `hhkb.conf` that isn't in this repo).
`keyd bind` needs your user to be in the `keyd` group (the installer adds it; log out and back in).

xkb itself uses `us` with the `altgr-intl` variant (AltGr+vowel = accented vowel, AltGr+n = ñ) and `caps:none`
(`~/.config/hypr/config/inputs.lua`).

The installer detects a ThinkPad (`/sys/class/dmi/id/product_version` / `product_family`) and only defaults to yes
there; on other machines it defaults to no (and `--yes` skips it). Without `/etc/keyd/thinkpad.conf`, `keyd.lua` does
nothing, so other keyboards keep their normal layout. To opt in on another laptop with an AT keyboard, answer yes in
the installer (or copy `system/etc/keyd/thinkpad.conf` to `/etc/keyd/` and enable keyd).

If you run keyd with your own configuration and do not want the swap, remove `/etc/keyd/thinkpad.conf` and run
`keyd bind reset`, or remove `require("config.keyd")` from `hyprland.lua` (an update restores that line).
