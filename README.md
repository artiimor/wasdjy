# wasdjy

My **Hyprland** desktop for **CachyOS / Arch Linux**: Hyprland with a Lua config, and **Quickshell** for everything else
(bar, launcher, menus, notifications, OSD, wallpaper, lock screen, polkit dialog and dock).
Two looks, switchable live: a tiling **Normal mode** and a floating, macOS-style **Mac mode**, with 24 color themes on top.

![Mac mode with floating windows, the macshell top bar and the dock](screenshots/mode-mac-dark.png)

Designed by me and implemented with help from [Claude Code](https://claude.com/claude-code).
[Omarchy](https://omarchy.org) inspired the desktop mode, the theme switcher and the per-theme backgrounds.

## Install

```sh
git clone https://github.com/artiimor/wasdjy.git ~/.local/share/wasdjy && ~/.local/share/wasdjy/install.sh
```

Or boot the ISO from the [`iso` release](https://github.com/artiimor/wasdjy/releases/tag/iso): it installs Arch Linux
with the whole desktop. Requirements, the installer step by step and uninstalling: **[docs/install.md](docs/install.md)**.

## Tour

Each part has its own tutorial, with screenshots and the commands behind it.

| | |
|---|---|
| [![Normal mode, tiling](screenshots/mode-normal-tiling.png)](docs/modes.md) | **[Normal mode and Mac mode](docs/modes.md)**<br>Tiling, scrolling or floating workspaces, titlebars, a dock, Spotlight and macOS-style bars. Switch the whole look with Super+Shift+T. |
| [![The same desktop in four themes](screenshots/themes-collage.png)](docs/themes.md) | **[Themes, fonts and backgrounds](docs/themes.md)**<br>24 themes (8 of them light) recolor Hyprland, Quickshell, terminals, Neovim, GTK and Qt at once. Fonts, gaps, contrast and a wallpaper per theme. |
| [![System menu](screenshots/system-menu.png)](docs/launcher.md) | **[Launcher, menus and notifications](docs/launcher.md)**<br>App launcher, clipboard, emoji, power menu, the system menu, Spotlight, notifications, OSD and lock screen. |
| [![fastfetch with the wasdjy logo](screenshots/terminal-fastfetch.png)](docs/terminal.md) | **[The terminal](docs/terminal.md)**<br>Ghostty, starship, Neovim on mini.nvim, btop and fastfetch with the wasdjy logo, all following the theme. |
| [![Keybinding cheatsheet](screenshots/launcher-keys.png)](docs/keybindings.md) | **[Keybindings](docs/keybindings.md)**<br>Every shortcut, and the keyd remapping. Super+/ shows the cheatsheet on screen. |
| [![First-run welcome](screenshots/welcome-1.png)](docs/welcome-languages.md) | **[First run and languages](docs/welcome-languages.md)**<br>The welcome wizard, and how to translate the desktop (Spanish is included). |
| [![wasdjy-doctor](screenshots/doctor-terminal.png)](docs/maintenance.md) | **[Updating and troubleshooting](docs/maintenance.md)**<br>`wasdjy-update`, `wasdjy-doctor`, `wasdjy-refresh`, migrations and the fixes for common problems. |

More: **[Customizing](docs/customizing.md)** (what an update keeps and what it overwrites) and
**[Development](docs/development.md)** (repository layout, tests and the developer guides).

"Super" in the docs is whatever key Hyprland receives as Super. With the bundled keyd config it's the physical left
**Alt** key (see [keyd](docs/keybindings.md#keyboard-remapping-keyd)).

## What's in it

- **Hyprland 0.57+ with a Lua config**: dwindle tiling, 10 workspaces per monitor, touchpad gestures, gaming rules.
- **Quickshell** replaces waybar, wofi, swaync, swayosd, hyprpaper, hyprlock and the polkit agent. Laptop or desktop is
  detected at runtime (battery and brightness only show when the hardware has them).
- **Two profiles**, [Mac mode and Normal mode](docs/modes.md), and a **per-workspace layout**: tiling, scrolling or desktop mode.
- **Titlebars** on floating windows with a patched `hyprbars` (package `wasdjy-hyprbars`, rebuilt for every Hyprland release).
- **[24 color themes](docs/themes.md)**, a monospace font picker, window gaps, increase contrast and per-theme backgrounds.
- **[Launcher and system menu](docs/launcher.md)**: update, doctor, install optional apps, style, layout and power in one place.
- **[Terminal setup](docs/terminal.md)**: Ghostty, bash + starship, Neovim (mini.nvim; LazyVim as `lazyvim`), btop, fastfetch, eza/bat/fzf.
- **[Maintenance commands](docs/maintenance.md)**: `wasdjy-update`, `wasdjy-doctor`, `wasdjy-refresh`, `wasdjy-apps`.
- **System extras** (optional, under `system/`): greetd + ReGreet login screen, the "sobrio" Plymouth boot theme, a keyd
  config for a ThinkPad keyboard, automatic time zone, faillock, power saver on battery and lower RAM use.
- **Web apps**: Proton Mail, Calendar and Drive, WhatsApp and YouTube as Brave app windows, plus "Create webapp" in the launcher.

## The bar is a git subtree

`.config/quickshell/wasdjy-bar/` is the [wasdjy-bar](https://github.com/artiimor/wasdjy-bar) repo, squashed into this one with `git subtree`.
It is a plain folder for anyone cloning: no submodules. Run these from the repo root (add the remote once with
`git remote add wasdjy-bar https://github.com/artiimor/wasdjy-bar.git`):

```bash
# Pull changes made in wasdjy-bar
git subtree pull --prefix=.config/quickshell/wasdjy-bar wasdjy-bar master --squash

# Push changes made here back to wasdjy-bar
git subtree push --prefix=.config/quickshell/wasdjy-bar wasdjy-bar master
```

Keep commits that touch the bar separate from the rest, since `push` sends a whole commit. Pick one place to edit
the bar: editing it in both causes conflicts on `pull`.

## Credits and third-party assets

- [Hyprland](https://hypr.land), [hyprland-plugins / hyprbars](https://github.com/hyprwm/hyprland-plugins) (built with local patches into `wasdjy-hyprbars`),
  [Quickshell](https://quickshell.org), [uwsm](https://github.com/Vladimir-csp/uwsm).
- [Omarchy](https://omarchy.org): inspiration for desktop mode, the theme switcher and per-theme backgrounds.
- Color palettes are based on their original projects: Catppuccin, Dracula, Everforest, Gruvbox, Kanagawa, Rosé Pine and Tokyo Night.
- [apple_cursor](https://github.com/ful1e5/apple_cursor) (macOS cursor), packaged as `wasdjy-cursor`.
- Papirus icons, Breeze and adw-gtk3 come from the distribution packages.
- [mini.nvim](https://github.com/nvim-mini/mini.nvim) for the default Neovim setup and [LazyVim](https://www.lazyvim.org) for `lazyvim`.
- Pepe the Frog is a character created by Matt Furie. The wallpapers in `.config/backgrounds/` and `.config/themes/*/backgrounds/` and the
  ASCII art of the old fastfetch logos in `.config/fastfetch/` are derived from Pepe images.
- The web app icons in `.local/share/applications/icons/` are trademarks of their respective owners (Proton, WhatsApp, YouTube).

This repo doesn't currently include a license file. Third-party assets belong to their respective owners.
