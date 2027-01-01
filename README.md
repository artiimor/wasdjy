# wasdjy

A minimal **Hyprland** desktop for **CachyOS / Arch Linux**: Hyprland configured in Lua, and one
**Quickshell** shell ([wasdjy-bar](https://github.com/artiimor/wasdjy-bar)) for everything else.

How much of it is AI? Read [How I used AI](#how-i-used-ai).

## How I used AI

wasdjy started as a test project, to try building something with AI
([Claude Code](https://claude.com/claude-code)). Halfway through I had to admit I didn't understand a thing of what
was in it.

So I redid everything visual by hand with Quickshell, in [wasdjy-bar](https://github.com/artiimor/wasdjy-bar), then
refactored the whole project and learned the rest, to know what the hell it does.

What I did not redo by hand:

- **Scripts**: rewriting them just to say I had seemed ridiculous to me.
- **This README and the docs**: written by the AI.

## Install

On an existing CachyOS or Arch Linux system, as your user:

```sh
git clone https://github.com/artiimor/wasdjy.git ~/.local/share/wasdjy && ~/.local/share/wasdjy/install.sh
```

The installer asks before each step. Or start from scratch with the ISO of the
[`iso` release](https://github.com/artiimor/wasdjy/releases/tag/iso): it erases a disk and installs Arch Linux with
the whole desktop. Requirements, every step and how to revert: **[docs/install.md](docs/install.md)**.

## What you get

- **[Bar and shell](docs/bar.md)**: workspaces, a center pill with clock, launcher, theme picker, power menu, music and
  a file manager (yazi), status panels (audio, brightness, night light, Wi-Fi, Bluetooth, notifications), system tray,
  an auto-hiding dock, wallpaper and lock screen.
- **[Layouts](docs/layouts.md)**: every workspace is floating (the default, with titlebars), tiling or scrolling.
- **[11 color themes](docs/themes.md)**, 3 of them light, that recolor Hyprland, the shell, terminal, Neovim, GTK and
  Qt at once, each with its own wallpapers.
- **[Terminal](docs/terminal.md)**: Ghostty, bash + starship, eza, bat, fzf, btop and fastfetch.
- **[Neovim](docs/neovim.md)**: `nvim` is LazyVim, `minivim` a small mini.nvim setup.
- **[Maintenance](docs/maintenance.md)**: `wasdjy-update`, `wasdjy-doctor`, `wasdjy-refresh` and migrations.
- **System extras**, each one optional: greetd + ReGreet login, Plymouth and Limine branding, keyd for ThinkPad
  keyboards, automatic time zone, power saver on battery and lower RAM use.
- **Web apps**: Proton Mail, Calendar and Drive, WhatsApp and YouTube as Brave app windows.

## First keys

| Keys | Action |
|---|---|
| Super+Space | App launcher |
| Super+Enter | Terminal |
| Super+F / Super+Shift+F | yazi in the bar / Dolphin |
| Super+T | Themes |
| Super+Alt+D | Layout of this workspace: floating, scrolling, tiling |
| Super+H / J / K / L | Move focus |
| Super+1 … 0 | Workspaces |
| Super+W | Close window |
| Super+Escape | Power menu |

All of them: **[docs/keybindings.md](docs/keybindings.md)**. If you install the ThinkPad keyd config, Super is the
physical left **Alt** key.

## Documentation

| Page | What is in it |
|---|---|
| [Installation](docs/install.md) | Requirements, installer steps, ISO, manual install, uninstall |
| [Keybindings](docs/keybindings.md) | All shortcuts, gestures and keyd |
| [Bar and shell](docs/bar.md) | Bar, dock, launcher, panels, lock screen, web apps |
| [Layouts and title bars](docs/layouts.md) | Floating, scrolling, tiling |
| [Themes and backgrounds](docs/themes.md) | The themes, wallpapers, making your own |
| [Terminal](docs/terminal.md) | Ghostty, shell, btop, fastfetch |
| [Neovim](docs/neovim.md) | The two setups and their keys |
| [Hyprland configuration](docs/hyprland.md) | Config files, window rules, idle, environment |
| [Customizing](docs/customizing.md) | What an update keeps, your own files, languages |
| [Maintenance](docs/maintenance.md) | Update, check, restore, troubleshooting |
| [Development](docs/development.md) | Repo layout, migrations, packages, ISO build |

## Credits and third-party assets

Omarchy, Pepe, the wallpapers and the software behind wasdjy: **[CREDITS.md](CREDITS.md)**.

This repo doesn't currently include a license file. Third-party assets belong to their respective owners.
