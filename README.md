# wasdjy

My **Hyprland** desktop for **CachyOS / Arch Linux**: Hyprland with a Lua config, and **Quickshell** for everything else
(bar, launcher, menus, notifications, OSD, wallpaper, lock screen, polkit dialog and dock).
Two looks, switchable live: a tiling **Normal mode** and a floating, macOS-style **Mac mode**, with 24 color themes on top.

![Mac mode with floating windows, the macshell top bar and the dock](screenshots/mac.png)

Designed by me and implemented with help from [Claude Code](https://claude.com/claude-code).
[Omarchy](https://omarchy.org) inspired the desktop mode, the theme switcher and the per-theme backgrounds.

```sh
git clone https://github.com/artiimor/wasdjy.git ~/.local/share/wasdjy && ~/.local/share/wasdjy/install.sh
```

**Manuals**: [Keybindings](docs/keybindings.md) · [Customizing](docs/customizing.md) ·
[Profiles, themes and desktop mode](docs/desktop.md) · [Installation in detail](docs/install.md) ·
[Development](docs/development.md)

## Contents

- [Tour](#tour)
- [Features](#features)
- [Installation](#installation)
- [Keybindings](#keybindings)
- [Customizing](#customizing)
- [Updating](#updating)
- [Troubleshooting](#troubleshooting)
- [Languages](#languages)
- [Credits and third-party assets](#credits-and-third-party-assets)

## Tour

"Super" below is whatever key Hyprland receives as Super. With the bundled keyd config it's the physical left **Alt** key
(see [keyd](docs/keybindings.md#keyboard-remapping-keyd)).

### Tiling (Normal mode)

![Normal mode: three tiled Ghostty windows with fastfetch, Neovim and a file tree](screenshots/tiling.png)

Dwindle tiling with the Quickshell top bar; every workspace starts tiling.
**Super+Enter** opens a terminal, **Super+H/J/K/L** moves focus, **Super+B** hides or shows the bar.
The bar has no background by default and its icons turn light or dark to match the wallpaper;
double-click an empty spot on it to toggle a solid background (remembered across restarts).

### Floating workspaces (desktop mode)

![Desktop mode in Normal mode: floating windows with titlebars and the dock](screenshots/desktop-mode.png)

**Super+Alt+D** turns the current workspace into a floating desktop: titlebars, minimize,
edge snapping and an auto-hiding dock at the bottom. The workspace number gets a box in the bar.
[Details](docs/desktop.md#desktop-mode-floating-workspaces).

### Mac mode, dark and light

| Dark | Dark, Spotlight (Super+Space) |
|---|---|
| ![Mac mode with the dark Grafito theme](screenshots/mac.png) | ![Spotlight search open in dark Mac mode](screenshots/mac-spotlight.png) |
| **Light** | **Light, Spotlight (Super+Space)** |
| ![Mac mode with the Rosé Pine Dawn light theme](screenshots/mac-light.png) | ![Spotlight search open in light Mac mode](screenshots/mac-light-spotlight.png) |

The second profile: the macshell top bar, Spotlight, rounded corners,
and every workspace floating. A light color theme turns it light automatically.
Switch profiles with **Super+Shift+T**. [Details](docs/desktop.md#desktop-profiles-mac-mode--normal-mode).

### Theme switching

![The same desktop in Grafito, Tokyo Night, Gruvbox and Rosé Pine Dawn](screenshots/themes.png)

One `theme.json` per theme recolors Hyprland, Quickshell, the terminals, Neovim, GTK, Qt and more at once.
**Super+T** opens the picker: *Dark*, *Light* and *Font* tabs, a search box, and the palette of each theme.
[Details](docs/desktop.md#color-themes).

![Theme picker with Dark, Light and Font tabs and palette swatches](screenshots/theme-menu.png)

### System menu

| System menu (Super+M) | Style › |
|---|---|
| ![System menu: Update, Doctor, Style and Power](screenshots/system-menu.png) | ![Style submenu: theme, font, background, mode and increase contrast](screenshots/style-menu.png) |
| **Mac mode: the bar's System popup** | **Mac mode: Appearance (Super+M)** |
| ![Mac mode System popup with memory, CPU temperature, power mode, update, doctor, appearance and power](screenshots/mac-system.png) | ![Appearance window with mode, font and theme grid](screenshots/appearance.png) |

Everything you maintain or restyle, in one place. **Super+M** opens
*Update* ([`wasdjy-update`](#updating)), *Doctor* ([`wasdjy-doctor`](#troubleshooting)), *Install apps* ([optional apps](docs/install.md#optional-apps)), *Style ›* (theme, font,
font size, window gaps, background, Mac / Normal mode and increase contrast, each showing its current value), *Welcome* (the
[first-run wizard](docs/desktop.md#first-run-welcome) again) and *Power ›*.
Arrows or hjkl to move: Right / l opens a submenu, Left / h goes back.

In Mac mode the same lives where macOS puts it: the bar's **System** popup shows memory and CPU temperature, the
power mode and *Software Update…*, *Doctor…*, *Install apps…*, *Appearance Settings…* and *Power…*; **Super+M** opens the
**Appearance** window (mode, font and a grid of theme cards, dark or light).

### Launcher, backgrounds and cheatsheet

| Launcher (Super+Space) | Background picker (Super+Ctrl+B) | Keybinding cheatsheet (Super+/) |
|---|---|---|
| ![App launcher](screenshots/launcher.png) | ![Background picker](screenshots/backgrounds.png) | ![Keybinding cheatsheet](screenshots/keybindings.png) |

App launcher, clipboard history, emoji picker, power menu, file search, the system menu, the theme / background /
profile menus and the cheatsheet are all the same Quickshell launcher in different modes. Their labels follow your
[language](#languages).

## Features

- **Hyprland 0.57+ with a Lua config** (`.config/hypr/hyprland.lua` + `config/*.lua`): dwindle tiling,
  10 independent workspaces per monitor, touchpad gestures, gaming workspace rules, zoom.
- **Quickshell** (`.config/quickshell`) replaces waybar, wofi, swaync, swayosd, hyprpaper, hyprlock and the polkit agent:
  bar, app launcher and menus (power, power profiles, clipboard, emoji, themes, backgrounds, profiles, keybinding cheatsheet,
  file search, Wi-Fi via `networkmanager_dmenu` and Bluetooth via `bzmenu`), notifications, volume/brightness OSD, night light
  (hyprsunset), wallpaper, lock screen and polkit dialog. `hyprlock` stays as a fallback. Laptop or desktop is detected at runtime:
  the battery indicator only shows when UPower reports a laptop battery, and brightness (bar, sliders, OSD, keys) only when
  there is a panel in `/sys/class/backlight`, in both profiles. On a laptop, a notification warns at 15% battery and a
  critical one at 5% (both profiles).
- **Two desktop profiles**, *Mac mode* and *Normal mode*, switchable live with **Super+Shift+T**, *Style › Mode* or
  the Appearance window (`wasdjy-config`).
- **Per-workspace layout** (**Super+Alt+D**, shown by an icon in the bar): tiling, scrolling or desktop mode (floating windows, minimize, a dock and
  macOS-style edge snapping).
- **Titlebars** on floating windows (minimize / maximize / close as minimal icons on the right; macOS-style dots on the left in Mac mode), using a patched `hyprbars` plugin
  (package `wasdjy-hyprbars`, rebuilt for every Hyprland release).
- **Color theme switcher** (**Super+T**, `wasdjy-theme`): one `theme.json` per theme recolors Hyprland, Quickshell, hyprlock,
  Ghostty, btop, fzf, GTK, Qt/KDE, fastfetch and running Neovim instances at once. 24 themes, 8 of them light.
- **Monospace font picker** (**Super+T**, "Font" tab, `wasdjy-font`) for Ghostty and the Normal mode titlebars.
- **Window gaps** (none, small or large: `wasdjy-gaps`) and **terminal font size** (`wasdjy-font --size`).
- **Increase contrast** (`wasdjy-contrast`, Control Center tile in Mac mode, bar button in Normal mode): borders in the text color, purer text, GTK high contrast and stronger terminal/Neovim colors. Or *interface only*: floating window borders, titlebars and the shell.
- **Per-theme backgrounds** (**Super+Ctrl+B**, `wasdjy-background`), remembered per theme.
- **[First-run welcome](docs/desktop.md#first-run-welcome)**: theme and mode, language and keyboard layout, network and basic shortcuts on the first login.
- **[System menu](#system-menu)**, like Omarchy's (**Super+M**): *Update*, *Doctor*, *Install apps*, *Style ›*, *Welcome* and *Power ›*. In
  Mac mode, the bar's System popup and the Appearance window.
- **Maintenance commands**: [`wasdjy-update`](#updating), [`wasdjy-doctor`](#troubleshooting) and
  [`wasdjy-refresh`](#restoring-an-apps-config-wasdjy-refresh).
- **Terminal setup**: Ghostty, bash + starship, a minimal Neovim built on mini.nvim (colors generated from the theme with
  mini.hues; LazyVim, available as `lazyvim`, shares the same colors and keeps `miami` and `basalt` colorschemes),
  btop, eza/bat/fzf aliases, fastfetch with an ASCII Pepe tinted with the theme accent.
- **System extras** (optional, under `system/`): greetd + ReGreet login screen, the "sobrio" Plymouth boot theme (plain neutral gray),
  a keyd config for a ThinkPad keyboard, automatic time zone from the network, 10 password attempts before lockout (faillock), the power saver profile on battery (udev) and lower RAM use (tmpfiles, modprobe).
- **Web apps** (`.local/share/applications`): Proton Mail, Proton Calendar, Proton Drive, WhatsApp and YouTube as Brave app windows.
  "Create webapp" and "Remove webapp" in the launcher (and Spotlight) add or remove your own (`quickshell/scripts/webapp`).

## Installation

**From the ISO** (a new machine, nothing installed): download the ISO from the
[`iso` release](https://github.com/artiimor/wasdjy/releases/tag/iso), write it to a USB stick
(`sudo dd if=wasdjy-*.iso of=/dev/sdX bs=4M status=progress`) and boot it. The installer starts by itself: keyboard,
network, disk, user, optional disk encryption, language and time zone, and it installs Arch Linux with the whole
desktop. Details: [Install ISO](docs/install.md#install-iso).

**On an existing CachyOS or Arch install**, requirements:

- **CachyOS or Arch Linux** (the installer needs `pacman`; it refuses to run without it). On plain Arch, the optional apps CachyOS ships prebuilt (`brave-bin`, `proton-pass`, `claude-code`) come from the AUR (with `makepkg` if there's no `paru`/`yay`), so the first install takes longer; Plymouth also needs the `plymouth` hook and `splash` on the kernel command line (the installer warns if they're missing).
- **Hyprland 0.57 or newer** (the config is Lua, which older versions don't support).
- A normal user with `sudo`. Don't run the installer as root (it refuses).
- Internet access for the packages. The installer adds the **wasdjy pacman repo** to `/etc/pacman.conf` (signed with
  [`pkg/wasdjy.gpg`](pkg/wasdjy.gpg), served from this repo's GitHub releases) and installs the `wasdjy-desktop`
  metapackage, which pulls in the whole desktop plus our own packages (`wasdjy-hyprbars`, `wasdjy-cursor`,
  `wasdjy-plymouth`) and prebuilt AUR ones (`bzmenu`, `whitesur-icon-theme`…). Nothing is downloaded or built by hand.

```sh
git clone https://github.com/artiimor/wasdjy.git ~/.local/share/wasdjy
~/.local/share/wasdjy/install.sh          # asks before each step (Enter = yes)
~/.local/share/wasdjy/install.sh --yes    # does everything without asking (-y also works)
```

It installs the packages, copies the config to `~/.config` (backing up whatever it overwrites), sets the theme and
profile and, if you want, the system parts (login screen, boot theme, keyd…). It's safe to re-run.
When it finishes, reboot and pick the **Hyprland (uwsm-managed)** session. Step by step, manual install and
uninstalling: [docs/install.md](docs/install.md).

The repo stays in `~/.local/share/wasdjy` (like Omarchy): its `bin/` holds the `wasdjy-*` commands and is added to
the `PATH` by `~/.config/uwsm/env` (Hyprland session) and `~/.profile` (TTY/ssh). Cloned somewhere else, the installer
links `~/.local/share/wasdjy` to your clone. The old names (`~/.config/themes/theme-set`…) are kept for now as
symlinks to the new ones.

## Keybindings

**Super+/** shows the cheatsheet on screen. The full list, with the keyd remapping (Super is the left Alt key on the
ThinkPad keyboard), is in **[docs/keybindings.md](docs/keybindings.md)**.

## Customizing

`~/.config` is a copy of the repo, and every update copies it again. To keep your changes:

- Put them in the **user files**, loaded last: `~/.config/hypr/config/user.lua` (binds, Hyprland options),
  `~/.config/ghostty/user.ghostty` and `~/.config/nvim/lua/user.lua`.
- Machine settings go in `hypr/config/monitors.lua`, `variables.lua` (default apps) and `inputs.lua` (keyboard,
  gestures). These, the user files and your active theme are never overwritten.
- Your own themes and wallpapers go in new folders under `~/.config/themes/`.

Any other edit in `~/.config` is replaced on the next update (the old copy is kept in
`~/.local/state/wasdjy/backup/<date>`). Details and examples: **[docs/customizing.md](docs/customizing.md)**.

## Updating

```sh
wasdjy-update          # also in the launcher ("Update wasdjy") and the system menu
wasdjy-update --yes    # without asking before pacman -Syu
```

`wasdjy-update` pulls the repo (`git pull --ff-only`, so local commits or changes stop it), shows the new commits,
offers `sudo pacman -Syu` (CachyOS's snap-pac already takes a snapper snapshot before it; it also updates the
wasdjy packages, e.g. `wasdjy-hyprbars` for a new Hyprland) and, if the repo changed
(or a migration that failed last time is still pending), runs `install.sh --update`: only steps 3 and 4, without
asking. That runs the pending **migrations** (one-off scripts in `migrations/` that bring existing installs up to
date: renamed files, new packages…; a fresh install marks them all as applied), copies the files (keeping
[yours](#customizing)) and re-applies your theme and profile, which reloads Hyprland and Quickshell.

To re-run the full installer instead (answer "no" to the steps you don't need):

```sh
cd ~/.local/share/wasdjy && git pull && ./install.sh
```

### Restoring an app's config: `wasdjy-refresh`

```sh
wasdjy-refresh                 # list the apps (the files and folders in the repo's .config)
wasdjy-refresh quickshell      # restore ~/.config/quickshell from the repo
wasdjy-refresh --all hypr      # same, also resetting the machine and user files
```

It copies `~/.config/<app>` from the repo like the installer does: `monitors.lua`, `variables.lua`, `inputs.lua`,
`themes/current` and the `user.*` files are kept, unless you pass `--all`. Whatever it overwrites goes to
`~/.local/state/wasdjy/backup/<date>`. Then it re-applies your theme and profile.

### Re-applying without copying

```sh
wasdjy-theme --reapply     # colors
wasdjy-config --reapply    # profile (icons, Qt, GTK, Hyprland reload, Quickshell restart)
hyprctl reload             # Hyprland config
```

`hyprbars` must match the Hyprland version: `wasdjy-hyprbars` is rebuilt for each Hyprland release, so
`sudo pacman -Syu` updates both together.

## Troubleshooting

Start with **`wasdjy-doctor`** (also "Check wasdjy" in the launcher, and *Doctor* in the system menu). It checks:

- **Packages**: the wasdjy repo in `/etc/pacman.conf` and the installer's package lists ([`lib/packages.sh`](lib/packages.sh),
  without the optional apps).
- **Services**: NetworkManager, bluetooth and power-profiles-daemon, plus greetd, keyd and NetworkManager-dispatcher
  if you installed them.
- **Configuration**: broken symlinks, a valid `themes/current`, and apps in `~/.config` that differ from the repo
  (your machine and user files don't count).
- **Migrations**: pending ones.
- **Desktop**: inside Hyprland, `hyprctl configerrors` and `hyprbars` loaded; Quickshell running.

Each line is ✓ (fine), ✗ (fails) or ! (warning), with a hint to fix it, e.g. `wasdjy-refresh <app>` for an app that
differs from the repo. `whitesur-icon-theme` also counts as installed if you copied it to `~/.local/share/icons/WhiteSur`.

Then it lists what it knows how to fix and asks before doing it (`wasdjy-doctor --yes` doesn't ask): the repo, missing packages
(`sudo pacman -S --needed`; without the repo, the AUR ones built like the installer does), services not enabled
(`sudo systemctl enable --now`), pending migrations (`wasdjy-migrate`) and, inside Hyprland, a stopped Quickshell.
Apps that differ from the repo aren't touched (that would overwrite your changes), nor `hyprbars` or config errors:
only their hint. After fixing it checks again, and exits with 1 if something still fails (warnings don't count),
0 otherwise.

| Problem | Fix |
|---|---|
| No titlebars / `hyprbars` version mismatch after updating Hyprland | `sudo pacman -Syu`: `wasdjy-hyprbars` is rebuilt for each Hyprland release (a brand-new one may take a while). Without it, everything else works. |
| An app's config is broken after editing it | `wasdjy-refresh <app>` restores it from the repo (your old copy goes to the backup). |
| Mac mode looks exactly like Normal mode | macshell isn't at `~/.config/quickshell/macshell/`: `wasdjy-refresh quickshell`. |
| Missing icons in Mac mode | Sur inherits from WhiteSur: check that `whitesur-icon-theme` is installed. |
| Super shortcuts do nothing, or Alt and Super are swapped on a non-ThinkPad keyboard | `hypr/config/keyd.lua` rebinds keyd at startup, only when `/etc/keyd/thinkpad.conf` exists. If you don't want the swap, remove that file and run `keyd bind reset`; if you run keyd with your own configs that include `thinkpad.conf`, remove `require("config.keyd")` from `hyprland.lua`. If you're not in the `keyd` group, log out and back in after the installer adds you. |
| Bar, launcher or wallpaper missing | Start Quickshell by hand to see errors: `qs` (and `qs -p ~/.config/quickshell/macshell` in Mac mode). |
| Colors look wrong or half-applied | `wasdjy-theme --reapply`, then reopen GTK/Qt apps and btop. |
| Qt apps ignore the theme | They need `QT_QPA_PLATFORMTHEME=qt6ct` (set in `uwsm/env`, read by `environment.lua`); log in through the uwsm session. |
| Cursor is Adwaita instead of macOS | `wasdjy-cursor` wasn't installed: `sudo pacman -S wasdjy-cursor` and re-run the installer's step 3. |
| Lock screen closed and the screen is red | `misc.allow_session_lock_restore` is enabled: run `qs ipc call lock lock` from a TTY, or `hyprlock`. |
| Wi-Fi / Bluetooth menus don't open | Check `networkmanager-dmenu` and `bzmenu` are installed and NetworkManager / bluetooth services are enabled (`wasdjy-doctor`, installer step 6). |
| Brave still draws its own window buttons | Close Brave and re-run the installer (it only edits Brave's preferences while Brave is closed), or enable "Use system title bar and borders" in `brave://settings/appearance`. |

## Languages

Everything is written in English and translated at runtime: the Quickshell bar, launcher and menus, macshell
(Mac mode), the theme scripts, `webapp` and `install.sh`. The language is the first one set of `LC_ALL`,
`LC_MESSAGES` and `LANG` (`es_ES.UTF-8` → `es`); English if there's no translation for it, and any missing string
also falls back to English. Dates follow your system locale (`LC_TIME`). Only Spanish (`es`) is included for now.

To add a language, copy the three `es.json` files to `<language>.json` (e.g. `fr.json`) and translate the values,
keeping the keys and the `%1`, `%2`… placeholders:

- `.config/quickshell/i18n/` (bar, launcher, menus, notifications, lock screen)
- `.config/quickshell/macshell/i18n/` (Mac mode)
- `lib/i18n/` (`wasdjy-*` scripts, `webapp`, night light tooltip, `install.sh` and the login screen clock format)

## Credits and third-party assets

- [Hyprland](https://hypr.land), [hyprland-plugins / hyprbars](https://github.com/hyprwm/hyprland-plugins) (built with local patches into `wasdjy-hyprbars`),
  [Quickshell](https://quickshell.org), [uwsm](https://github.com/Vladimir-csp/uwsm).
- [Omarchy](https://omarchy.org): inspiration for desktop mode, the theme switcher and per-theme backgrounds.
- Color palettes are based on their original projects: Catppuccin, Dracula, Everforest, Gruvbox, Kanagawa, Rosé Pine and Tokyo Night.
- [apple_cursor](https://github.com/ful1e5/apple_cursor) (macOS cursor), packaged as `wasdjy-cursor`.
- Papirus icons, Breeze and adw-gtk3 come from the distribution packages.
- [mini.nvim](https://github.com/nvim-mini/mini.nvim) for the default Neovim setup and [LazyVim](https://www.lazyvim.org) for `lazyvim`.
- Pepe the Frog is a character created by Matt Furie. The wallpapers in `.config/backgrounds/` and `.config/themes/*/backgrounds/` and the ASCII art in
  `.config/fastfetch/` are derived from Pepe images.
- The web app icons in `.local/share/applications/icons/` are trademarks of their respective owners (Proton, WhatsApp, YouTube).

This repo doesn't currently include a license file. Third-party assets belong to their respective owners.
