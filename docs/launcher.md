# Launcher, menus and shell pieces

The Quickshell shell replaces wofi, swaync, swayosd, hyprlock and the polkit agent. This guide covers the **launcher**
(one window, many modes), the **system menu**, the Mac mode equivalents (System popup, Appearance window, Spotlight)
and the small pieces that talk to you: notifications, OSD, night light, lock screen, polkit dialog and battery warnings.

- [The launcher](#the-launcher)
- [Apps](#apps)
- [Clipboard, emoji and power](#clipboard-emoji-and-power)
- [Themes, backgrounds and profiles](#themes-backgrounds-and-profiles)
- [Keybinding cheatsheet](#keybinding-cheatsheet)
- [Wi-Fi and Bluetooth](#wi-fi-and-bluetooth)
- [Web apps](#web-apps)
- [System menu](#system-menu)
- [Mac mode: System popup, Appearance, Spotlight](#mac-mode-system-popup-appearance-spotlight)
- [Notifications](#notifications)
- [Volume and brightness OSD, night light](#volume-and-brightness-osd-night-light)
- [Lock screen, polkit dialog, battery](#lock-screen-polkit-dialog-battery)
- [Customize](#customize)
- [If something doesn't work](#if-something-doesnt-work)
- [Related](#related)

## The launcher

One search window with several modes. Every mode is a Super shortcut; press it again to close the window.
Everything it lists is read live (apps from the `.desktop` files, themes from `~/.config/themes`, shortcuts from Hyprland),
and the labels follow your [language](welcome-languages.md).

| Mode | Open it | You can also run |
|---|---|---|
| Apps | **Super+Space** (Normal mode), **Super+Shift+Space** (both modes) | `qs ipc call launcher apps` |
| Apps, opened floating | **Super+Alt+Space** | `qs ipc call launcher appsFloat` |
| Clipboard | **Super+Ctrl+V** | `qs ipc call launcher clipboard` |
| Emoji | **Super+.** | `qs ipc call launcher emoji` |
| Power | **Super+Esc** | `qs ipc call launcher power` |
| Themes and fonts | **Super+T** | `qs ipc call launcher themes` |
| Mode (Mac / Normal) | **Super+Shift+T** | `qs ipc call launcher configs` |
| Backgrounds | **Super+Ctrl+B** | `qs ipc call launcher backgrounds` |
| Keybinding cheatsheet | **Super+/** | `qs ipc call launcher keys` |
| System menu | **Super+M** (Normal mode) | `qs ipc call launcher menu` |
| Style submenu | from the system menu | `qs ipc call launcher style` |
| Power profile | click the power profile icon in the bar | `qs ipc call launcher profiles` |

Keys in every mode: type to filter, **Up/Down** (or **Tab/Shift+Tab**, **Ctrl+J/K**) to move, **PageUp/PageDown** to jump,
**Enter** or a click to pick, **Esc** to close. In the short menus without a search box (power, system, style, backgrounds),
**h j k l** work as the arrow keys.

## Apps

![The app launcher with a search box and a list of applications](../screenshots/launcher-apps.png)

Type part of a name (or a keyword such as "browser") and press Enter. Terminal apps open in Ghostty. With
**Super+Alt+Space** the app opens floating, centered, at 65% of the screen instead of following the tiling layout.

## Clipboard, emoji and power

**Clipboard** lists the history kept by `cliphist`. Picking an entry copies it and pastes it into the focused window
(it sends Shift+Insert, which works in almost every app).

![Emoji picker with a search box](../screenshots/launcher-emoji.png)

**Emoji** reads the system emoji list (`/usr/share/unicode/emoji/emoji-test.txt`, no skin-tone variants) and also copies and pastes.

![Power menu: lock, suspend, log out, restart, shut down](../screenshots/launcher-power.png)

**Power** has Lock, Suspend, Log out, Restart and Shut down. Suspend locks the screen first.

## Themes, backgrounds and profiles

**Super+T** opens the theme picker with three tabs, *Dark*, *Light* and *Font* (switch with **Tab** or **Left/Right**).
Each theme row shows its palette. **Super+Ctrl+B** lists the backgrounds of the current theme, and the last row
*Add wallpapers…* opens an image picker. **Super+Shift+T** switches between Mac mode and Normal mode. The mode menu
only offers those two; in Mac mode light or dark comes from the color theme. Details on themes, fonts and backgrounds:
[themes.md](themes.md); on the two modes: [modes.md](modes.md).

## Keybinding cheatsheet

![The keybinding cheatsheet listing descriptions and key combinations](../screenshots/launcher-keys.png)

**Super+/** lists every shortcut that has a `description` in `~/.config/hypr/config/*.lua`, built from `hyprctl binds`,
so it always matches your config (including binds you add in `user.lua` if you give them a description). You can search it.
Picking a row only closes it. The full list also lives in [keybindings.md](keybindings.md).

## Wi-Fi and Bluetooth

Click the network icon in the bar to open the Wi-Fi menu: it is `networkmanager_dmenu` using the launcher as its menu
(config: `~/.config/networkmanager-dmenu/`). Passwords are typed with the field hidden.

Click the Bluetooth icon for `bzmenu`, also drawn by the launcher. Behind both is the generic `dmenu` mode, used by
`~/.config/quickshell/scripts/dmenu-qs` (the dmenu-style helper).

## Web apps

wasdjy ships Proton Mail, Proton Calendar, Proton Drive, WhatsApp and YouTube as Brave app windows (their `.desktop` files
in `~/.local/share/applications`). Two more entries manage your own: **Create webapp** and **Remove webapp**
(search "webapp" in the launcher, or in Spotlight in Mac mode).

**Create webapp** asks, in the centered launcher: name, URL (`https://` is added if missing) and an icon URL (png, svg,
jpg or ico; pick *Automatic* to use the site's `apple-touch-icon` or favicon). It then writes
`~/.local/share/applications/<name>.desktop` with `--app=<URL>` and the icon in `~/.local/share/applications/icons/`, and
sends a notification. It needs Brave (or Chromium / Chrome). It refuses names that clash with a system app and asks
before replacing one of your own.

**Remove webapp** lists the apps whose launcher contains `--app=`, asks for confirmation and deletes the entry and its icon.
You can also run `~/.config/quickshell/scripts/webapp` or `webapp --remove` from a terminal.

## System menu

![The system menu: update, doctor, install apps, style, layout, welcome, power](../screenshots/system-menu.png)

**Super+M** (Normal mode) opens one menu for what you maintain or restyle:

| Entry | What it does |
|---|---|
| Update | runs [`wasdjy-update`](maintenance.md) in Ghostty and keeps the window open to read the result |
| Doctor | runs `wasdjy-doctor` the same way |
| Install apps | runs `wasdjy-apps`, the optional-apps installer ([install.md](install.md#optional-apps)) |
| Style › | submenu, below |
| Layout › | tiling, floating or scrolling as the default for Normal-mode workspaces (not shown in Mac mode) |
| Welcome | opens the [first-run wizard](welcome-languages.md) again |
| Power › | the power menu |

**Right** or **l** opens a submenu, **Left** or **h** goes back to where you were.

![The Style submenu: theme, font, font size, gaps, background, mode, contrast](../screenshots/style-menu.png)

**Style ›** has: Theme › (Dark / Light), Font ›, Font size ›, Gaps ›, Background ›, Mode ›, Increase contrast, Dock
auto-hide and Hide bar. Rows with a current value show it on the right; picking a theme, font or gap value applies it
immediately.

## Mac mode: System popup, Appearance, Spotlight

![Mac mode System popup with memory, CPU temperature, power mode and maintenance entries](../screenshots/mac-system.png)

In Mac mode the same things live where macOS puts them. The bar's **System** popup shows memory and CPU temperature,
the power mode, then *Software Update…*, *Doctor…*, *Install apps…*, *Welcome…*, *Appearance Settings…* and *Power…*.

![The Appearance window with mode, font, theme grid, wallpaper, menu bar, Dock and accessibility](../screenshots/mac-appearance.png)

**Super+M** opens the **Appearance** window: mode, font, font size, gaps, a Dark/Light theme grid, wallpapers, automatic
hiding of the menu bar and the Dock, and *Increase Contrast* (Off, Everything, Interface only).

![Spotlight search with applications and documents](../screenshots/mac-spotlight.png)

**Super+Space** opens **Spotlight** instead of the launcher. It searches apps, evaluates math with `qalc` (Enter
copies the result) and finds files and folders under `~/` with `fd` (up to 6 hits, 6 levels deep; Enter opens them with
`xdg-open`). This file search exists only in Spotlight; the Normal-mode launcher searches apps only. **Super+Shift+Space**
still opens the regular launcher, and **Super+Esc** opens the Mac power menu (Lock, Sleep, Log Out, Restart, Shut Down).

## Notifications

![A notification toast at the top right](../screenshots/notification.png)

Quickshell is the notification server. Toasts appear top right below the bar for 4 s (low urgency), 6 s (normal) or until
you close them (critical); hovering pauses the timer.

![The notification center panel with history grouped by app](../screenshots/notification-panel.png)

**Super+A** (or a click on the bell in the bar) opens the notification center: history grouped by app, *Clear*, *Do not
disturb*, plus volume, brightness and music controls. **Esc** or a click outside closes it. **Right-click the bell** toggles
Do not disturb, which only lets critical notifications through. In Mac mode the same keys open macshell's own notification
center (*Clear All*, *No Notifications*).

From a script: `qs ipc call notifs toggle|dnd|clear`.

## Volume and brightness OSD, night light

![The volume OSD at the top right](../screenshots/osd-volume.png)

An OSD appears top right whenever the volume, the microphone or the brightness changes: media keys, the mouse wheel
on the bar icon, or the sliders. The volume keys run `wpctl` (5% steps, 100% max); the brightness keys call
`qs ipc call brightness up|down`. Brightness only shows if the machine has a backlight in `/sys/class/backlight`.

**Night light** talks to `hyprsunset`. In the Normal bar it is in the brightness popup (*Turn on / Turn off*, with
the temperature); in Mac mode it is *Night Shift* in the Control Center. The schedule is
`~/.config/hypr/hyprsunset.conf`; a manual "off" lasts until the schedule's next change. If `hyprsunset` isn't
running, the popup says so.

## Lock screen, polkit dialog, battery

**Super+Ctrl+L** locks (`loginctl lock-session`), as does Lock in the power menu. `hypridle` also dims the screen at
2.5 min, locks at 5 min, turns the screen off at 5.5 min and suspends at 15 min. The lock screen is a Wayland session lock
checked with PAM, and nothing outside it can unlock it: only the password. If Quickshell isn't running, `hyprlock` is the fallback.

When something needs privileges (`pkexec`, mounting disks…), Quickshell's polkit agent darkens the screen and shows an
*Authentication required* dialog: **Enter** authenticates, **Esc** cancels.

On a laptop, a notification warns at 15% battery and a critical one at 5%, only while discharging. Desktops show no
battery indicator and get no warnings.

## Customize

- Launcher logic and menus: `~/.config/quickshell/services/Launcher.qml`; look: `modules/LauncherWindow.qml`. Mac mode:
  `~/.config/quickshell/macshell/`. These files are overwritten by `wasdjy-update` (the old copy goes to
  `~/.local/state/wasdjy/backup/`); `wasdjy-refresh quickshell` restores the repo version. See [customizing.md](customizing.md).
- To change what a shortcut opens, add a bind in `~/.config/hypr/config/user.lua` (kept across updates) that runs one of the
  `qs ipc call launcher <mode>` commands above.
- Your web apps are plain `.desktop` files in `~/.local/share/applications`, so they survive updates.
- Wi-Fi menu look: `~/.config/networkmanager-dmenu/`. Idle and lock timings: `~/.config/hypr/hypridle.conf`.

## If something doesn't work

- **A shortcut does nothing**: Quickshell may not be running. Run `wasdjy-doctor`, or `wasdjy-refresh quickshell` and log in again.
- **Clipboard is empty**: it needs `cliphist` running; copy something first.
- **Wi-Fi or Bluetooth menu is empty**: check that NetworkManager (`nmcli`) or BlueZ (`bluetoothctl`) is up.
- **Create webapp says Brave or Chromium is needed**: install one, for example from `wasdjy-apps`.
- **No night light**: `hyprsunset` isn't running; start it from your Hyprland autostart.

## Related

[modes.md](modes.md) · [themes.md](themes.md) · [keybindings.md](keybindings.md) · [maintenance.md](maintenance.md) ·
[welcome-languages.md](welcome-languages.md) · [customizing.md](customizing.md) · [install.md](install.md)
