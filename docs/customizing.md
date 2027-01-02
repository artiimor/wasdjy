# Customizing

`~/.config` is a **copy** of the repo's `.config`, not a symlink. Every
[`wasdjy-update`](maintenance.md#updating) that brings changes copies it again, so where you make a change decides
whether it survives.

## What an update keeps

| Files in `~/.config` | On update |
|---|---|
| `hypr/config/monitors.lua` (screens) | Kept |
| `hypr/config/variables.lua` (default apps) | Kept |
| `hypr/config/inputs.lua` (keyboard, mouse, gestures) | Kept |
| `hypr/binds.txt` (keybindings) | Kept |
| `themes/current` (active theme) | Kept |
| `hypr/config/user.lua`, `ghostty/user.ghostty`, `nvim/lua/user.lua` | Kept |
| Files you add, such as your own theme or wallpapers | Kept |
| Every other file the repo ships | Overwritten, with a backup |

The backup is in `~/.local/state/wasdjy/backup/<YYYYmmdd-HHMMSS>/`, with the same relative path.

`~/.config/quickshell` is different: it comes from [wasdjy-bar](bar.md#working-on-the-bar) and is overwritten
without a backup.

`wasdjy-doctor` lists the apps that differ from the repo. `wasdjy-refresh <app>` restores one
([Maintenance](maintenance.md#restore-an-apps-config)).

## Your own files

They are loaded **last**, so they win over the defaults.

**Hyprland**, `~/.config/hypr/config/user.lua`:

```lua
hl.bind("SUPER + E", hl.dsp.exec_cmd("firefox"), { description = "Firefox" })
hl.config({ general = { gaps_out = 8 } })
```

**Ghostty**, `~/.config/ghostty/user.ghostty`:

```ini
font-size = 15
```

**minivim**, `~/.config/nvim/lua/user.lua`:

```lua
vim.o.wrap = true
```

## Colors

Do not edit generated files or a shipped `theme.json`: both are overwritten.
[Create your own theme](themes.md#create-your-own-theme) instead.

## Languages

wasdjy is in English and ships no translations. Dates follow your locale (`LC_TIME`).

- **Keyboard layout**: `kb_layout` in `~/.config/hypr/config/inputs.lua`.
- **Session language**: write `export LANG=es_ES.UTF-8` in `~/.config/uwsm/env.d/locale`, then log out and in.
- **Add a translation**: create `lib/i18n/<language>.json` in the repo (for example `fr.json`), a flat JSON object
  from English text to translation, keeping `%1`, `%2`. It covers `wasdjy-theme`, `wasdjy-background` and the
  login clock format. The bash scripts are English only.

The language is the first one set of `LC_ALL`, `LC_MESSAGES` and `LANG`.
