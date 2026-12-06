# Keybindings

**Super+/** shows the cheatsheet on screen (its labels follow your [language](welcome-languages.md)).
Everything here comes from [`binds.lua`](../.config/hypr/config/binds.lua) and
[`desktopmode.lua`](../.config/hypr/config/desktopmode.lua); gestures from
[`inputs.lua`](../.config/hypr/config/inputs.lua). Add your own in `~/.config/hypr/config/user.lua`
([Customizing](customizing.md)).

**Open it**: Super+/ (or "Keybinding cheatsheet" in the launcher). Sections:
[Apps and menus](#apps-and-menus) · [Windows](#windows) · [Workspaces and monitors](#workspaces-and-monitors) ·
[Hardware keys, gestures and mouse](#hardware-keys-gestures-and-mouse) · [Keyboard remapping (keyd)](#keyboard-remapping-keyd)

"Super" is whatever key Hyprland receives as Super. With the bundled keyd config it's the physical
left **Alt** key ([below](#keyboard-remapping-keyd)).

## Apps and menus

| Keys | Action |
|---|---|
| Super+Space | App launcher (Spotlight in Mac mode) |
| Super+Shift+Space | Quickshell app launcher (both profiles) |
| Super+Alt+Space | Quickshell app launcher; the app opens in a floating window |
| Super+Enter | Terminal (Ghostty) |
| Super+F | File manager (Dolphin) |
| Super+Ctrl+T | Text editor (GNOME Text Editor) |
| Super+Shift+C / XF86Calculator | Calculator (GNOME Calculator) |
| Ctrl+Shift+Esc | System monitor (btop in a terminal) |
| Super+M | System menu: Update, Doctor, Install apps, Style ›, Layout ›, Welcome, Power › (Normal mode); Appearance window (Mac mode) |
| Super+Esc | Power menu (macshell's in Mac mode) |
| Super+A | Notification center (macshell's control center in Mac mode) |
| Super+B | Show / hide the top bar (Normal mode only) |
| Super+Ctrl+V | Clipboard history |
| Super+. | Emoji picker |
| Super+T | Color theme and font menu |
| Super+Shift+T | Profile menu (Mac mode / Normal mode) |
| Super+Ctrl+B | Background picker |
| Super+Ctrl+Shift+B | Next background |
| Super+/ | Keybinding cheatsheet |
| Super+Shift+P | Screenshot of a region, saved in `Pictures/Screenshots` and copied (click the notification to open it) |
| Super+Ctrl+L | Lock screen |

The default apps are set in `~/.config/hypr/config/variables.lua`.

Inside the launcher and its menus: type to search, ↑/↓ (or Tab / Shift+Tab, Ctrl+J / Ctrl+K) to move, Enter to
open, Esc to close. In menus without a search box (system menu, Style) h/j/k/l work as arrows: → / l opens a
submenu, ← / h goes back. In menus with tabs (Super+T), ←/→ and Tab switch tabs.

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
| Super+Alt+D | Cycle this workspace's layout: tiling → [floating](modes.md#desktop-mode-titlebars-minimize-snapping-dock) → scrolling |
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
| Volume up / down / mute, mic mute | `wpctl` (volume capped at 100%, OSD shown by Quickshell); also on the lock screen |
| Play / pause / next / previous | `playerctl` |
| Brightness up / down | Quickshell brightness service (with OSD; first device in `/sys/class/backlight`, does nothing on desktops without one) |
| 4-finger horizontal swipe | Switch workspace |
| 3-finger swipe down | Close window |
| 3-finger swipe up | Fullscreen |
| 3-finger swipe left | Toggle floating |

In desktop mode, clicking a window raises it, dragging it to a screen edge snaps it, and double-clicking the
titlebar toggles maximize ([details](modes.md#desktop-mode-titlebars-minimize-snapping-dock)).

Mouse in the bar: clicking the volume icon opens pavucontrol (right click mutes, wheel changes volume), the network icon
opens the Wi-Fi menu, the Bluetooth icon opens `bzmenu`, the battery percentage opens the power profile menu, and the
⏻ button next to the workspaces opens the power menu.

The screen dims after 2.5 minutes idle, locks after 5, turns off after 5.5 and suspends after 15
(`hypr/hypridle.conf`).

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
