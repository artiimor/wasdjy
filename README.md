# wasdjy

My **Hyprland** desktop for **CachyOS / Arch Linux**: Hyprland with a Lua config, and **Quickshell** for everything else
(bar, launcher, panels, notifications, OSD, wallpaper, lock screen and polkit dialog).
A tiling desktop with scrolling and floating (desktop mode) workspaces on demand, and 17 color themes on top.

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
| [![Three tiled terminals](screenshots/mode-normal-tiling.png)](docs/modes.md) | **[Layouts](docs/modes.md)**<br>Tiling, scrolling or floating workspaces, with titlebars on floating windows. Super+Alt+D cycles a workspace's layout. |
| [![The same desktop in four themes](screenshots/themes-collage.png)](docs/themes.md) | **[Themes, fonts and backgrounds](docs/themes.md)**<br>17 themes (6 of them light) recolor Hyprland, Quickshell, terminals, Neovim, GTK and Qt at once. Fonts, gaps and a wallpaper per theme. |
| [![The volume OSD](screenshots/osd-volume.png)](docs/bar.md) | **[Bar, launcher and shell](docs/bar.md)**<br>App launcher, theme picker, audio, brightness, Wi-Fi, Bluetooth and notification panels, OSD and lock screen. |
| [![fastfetch with the wasdjy logo](screenshots/terminal-fastfetch.png)](docs/terminal.md) | **[The terminal](docs/terminal.md)**<br>Ghostty, starship, Neovim on mini.nvim, btop and fastfetch with the wasdjy logo, all following the theme. |
| [![wasdjy-doctor](screenshots/doctor-terminal.png)](docs/maintenance.md) | **[Updating and troubleshooting](docs/maintenance.md)**<br>`wasdjy-update`, `wasdjy-doctor`, `wasdjy-refresh`, migrations and the fixes for common problems. |

More: **[Keybindings](docs/keybindings.md)** (every shortcut and the keyd remapping),
**[Customizing](docs/customizing.md)** (what an update keeps and what it overwrites),
**[Languages](docs/languages.md)** (Spanish is included) and
**[Development](docs/development.md)** (repository layout, tests and the developer guides).

"Super" in the docs is whatever key Hyprland receives as Super. With the bundled keyd config it's the physical left
**Alt** key (see [keyd](docs/keybindings.md#keyboard-remapping-keyd)).

## What's in it

- **Hyprland 0.57+ with a Lua config**: dwindle tiling, 10 workspaces per monitor, touchpad gestures, gaming rules.
- **Quickshell** replaces waybar, wofi, swaync, swayosd, hyprpaper, hyprlock and the polkit agent.
- A **[per-workspace layout](docs/modes.md)**: tiling, scrolling or desktop mode.
- **Titlebars** on floating windows with the official `hyprbars` plugin (built locally by `hyprpm`).
- **[17 color themes](docs/themes.md)**, monospace fonts, window gaps and per-theme backgrounds.
- **[Bar and launcher](docs/bar.md)**: apps, themes, audio, brightness, network, Bluetooth, notifications and music.
- **[Terminal setup](docs/terminal.md)**: Ghostty, bash + starship, Neovim (mini.nvim; LazyVim as `lazyvim`), btop, fastfetch, eza/bat/fzf.
- **[Maintenance commands](docs/maintenance.md)**: `wasdjy-update`, `wasdjy-doctor`, `wasdjy-refresh`, `wasdjy-apps`.
- **System extras** (optional, under `system/`): greetd + ReGreet login screen, the "sobrio" Plymouth boot theme, a keyd
  config for a ThinkPad keyboard, automatic time zone, faillock, power saver on battery and lower RAM use.
- **Web apps**: Proton Mail, Calendar and Drive, WhatsApp and YouTube as Brave app windows.

## The bar is a separate repo

The bar is [wasdjy-bar](https://github.com/artiimor/wasdjy-bar). `install.sh` and `wasdjy-update` fetch it and merge it
into `~/.config/quickshell`, so a single `qs` runs everything. How to work on it: [docs/bar.md](docs/bar.md#working-on-the-bar).

## Credits and third-party assets

- [Hyprland](https://hypr.land), [hyprland-plugins / hyprbars](https://github.com/hyprwm/hyprland-plugins) (built by `hyprpm`),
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
