# Themes and backgrounds

wasdjy has 11 color themes, 3 of them light. One action recolors the bar, window borders, title bars, terminal,
Neovim, GTK and Qt apps and the wallpaper.

![The desktop with the Dracula theme](../screenshots/themes-collage.png)

## Use

| What | How |
|---|---|
| Theme picker | **Super+T**, then click a card (or **H / L** and **Enter**; **Esc** closes) |
| Apply a theme | `wasdjy-theme <folder>` |
| List themes | `wasdjy-theme` (`*` marks the active one) |
| Apply edits to the active theme | `wasdjy-theme --reapply` |
| Next background | **Super+Ctrl+Shift+B** |

## The themes

| Folder | Name | Type |
|---|---|---|
| `catppuccin-latte` | Catppuccin Latte | Light |
| `catppuccin-mocha` | Catppuccin Mocha | Dark |
| `classic-terminal` | Classic Terminal (macOS Terminal "Basic" with classic Vim syntax) | Light |
| `dracula` | Dracula | Dark |
| `gruvbox` | Gruvbox | Dark |
| `hackerman` | Hackerman (from Omarchy) | Dark |
| `hell-black` | Hell Black (from Omarchy's Matte Black) | Dark |
| `obsidian` | Obsidian (greyscale) | Dark |
| `snow` | Snow (greyscale) | Light |
| `srcery` | Srcery (default) | Dark |
| `tokyo-night` | Tokyo Night | Dark |

## What changes, and when

| App | When it updates |
|---|---|
| Bar, wallpaper, Hyprland, title bars | At once |
| Ghostty (including fastfetch output already on screen) and open Neovim windows | At once |
| GTK and Qt apps | Some switch at once; reopen the others |
| btop, LibreWolf, Firefox | Next launch |
| fzf | New terminals |
| `hyprlock` (fallback lock screen) | Next lock |
| Terminal inside the bar (files panel) | Next time you open it |

Generated files start with `Generado por wasdjy-theme`. Do not edit them: edit the theme's `theme.json`.
LibreWolf and Firefox are only themed if a profile already exists.

The terminal inside the bar uses a color scheme built from `term` when the `wasdjy-qmltermwidget`
[package](development.md#packages) is built. So only the shipped themes have one, and changes to their terminal
colors arrive with a package update.

The login screen (ReGreet) and the boot splash (Plymouth "sobrio") do not follow the theme.

## Backgrounds

Each theme has its wallpapers in `~/.config/themes/<theme>/backgrounds/` (`jpg`, `jpeg`, `png`, `webp`, `bmp`,
`gif`). The default meadow wallpaper (`pepes`) is always last in the list: a night version for dark themes and a
day version for light ones.

```sh
wasdjy-background              # list: name, path, 1 if active
wasdjy-background foo.jpg      # set one by file name ("pepes" for the default)
wasdjy-background --next       # next one
wasdjy-background --path       # path of the active one
```

To add wallpapers, copy images into the theme's `backgrounds/` folder. The choice is remembered per theme. With
nothing chosen, the first one is used.

## Create your own theme

1. Copy a theme: `cp -r ~/.config/themes/srcery ~/.config/themes/my-theme`
2. In `my-theme/theme.json`, change `name` and the colors. Add `"light": true` for a light theme.
3. Pick it with **Super+T**. The picker reads the list when `qs` starts: restart it if the theme is missing.

Your own theme folders survive updates. Edits to a shipped theme do not.

## theme.json

Colors are `#rrggbb`. Only `hypr.*` also accepts `#rrggbbaa`.

| Key | What it colors |
|---|---|
| `name` | Name shown in the picker |
| `light` | `true` for a light theme: light GTK and Qt, light icons |
| `ui` | Bar, panels, lock screen. `launcherBg` and `launcherSel` are the panel background and selected row; `border` is the thin border |
| `hypr.border` | Gradient of the focused window border |
| `hypr.inactive` | Border of other windows |
| `hypr.group` | Border of window groups |
| `term` | Terminal background, text, cursor, selection and the 16 ANSI colors (`colors`). Also used by btop, fzf and the prompt |
| `gtk` | Windows, header bars, cards and accent of GTK and Qt apps, and title bars |
| `visuals` | Corner radius: `hyprland.radius` and `quickshell.borderRadius` (square without it) |
| `nvim` | Fallback Neovim colorscheme name |
| `nvimColors` | Neovim colors, [below](#neovim-colors) |

### Neovim colors

Neovim uses its own colorscheme, `tema`, built from the theme ([Neovim](neovim.md#colors)).

| Key | Effect |
|---|---|
| `nvimColors.syn` | Syntax colors: `string`, `number`, `constant`, `identifier`, `parameter`, `fun`, `statement`, `keyword`, `operator`, `preproc`, `type`, `regex`, `punct`, `comment`, `special1`-`special3`. Without them the editor is almost grey |
| `nvimColors.base` | Optional palette for the editor, with the same keys as `ui`. When present, `ui` is ignored, so copy the whole `ui` block and adjust it |
| `nvimColors.ui` | Optional overrides: `panel`, `sel`, `cursorline`, `visual`, `nontext`, `special`, `whitespace`, `linenr`, `border`, `dim`, `accent`, `accent2`, `muted`, `red`, `yellow`, `ok`, `info`, `hint` |
| `nvimColors.groups` | Optional text color per highlight group: `{"<group>": "#rrggbb"}` |

The editor background stays transparent, so you see `term.background`. To try a theme without applying it:

```sh
TEMA_THEME_JSON=~/.config/themes/snow/theme.json nvim
```

## Troubleshooting

| Problem | What to do |
|---|---|
| `There is no theme "x"` | Use the folder name shown by `wasdjy-theme`. |
| Your theme is not in the picker | The folder needs a `theme.json`. Restart `qs`. |
| Edits are not visible | `wasdjy-theme --reapply` |
| An app keeps the old colors | Reopen it. |
