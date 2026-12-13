# Themes, fonts and backgrounds

wasdjy has 17 color themes (6 of them light). One command recolors the bar, window borders, terminal, Neovim, GTK/Qt apps and the wallpaper at once. The monospace font, window gaps and the wallpaper are separate settings that work with any theme.

![The same desktop in four different color themes](../screenshots/themes-collage.png)

## Contents

- [Open it](#open-it)
- [The themes](#the-themes)
- [What a theme changes](#what-a-theme-changes)
- [Create your own theme](#create-your-own-theme)
- [Font](#font)
- [Window gaps](#window-gaps)
- [Backgrounds](#backgrounds)
- [Customize](#customize)
- [Related](#related)
- [If something doesn't work](#if-something-doesnt-work)

## Open it

| What | How |
|---|---|
| Theme picker | **Super+T**, then click a card |
| Theme | `wasdjy-theme <folder>` (without argument: the list, * = active) |
| Font and size | `wasdjy-font` |
| Window gaps | `wasdjy-gaps` |
| Background | `wasdjy-background`; **Super+Ctrl+Shift+B** moves to the next one |

After editing the active theme's `theme.json`: `wasdjy-theme --reapply`.

## The themes

| Folder | Name | Type | Neovim colorscheme |
|---|---|---|---|
| `basalt` | Basalt | dark | basalt |
| `catppuccin-latte` | Catppuccin Latte | **light** | catppuccin-latte |
| `catppuccin-mocha` | Catppuccin Mocha | dark | catppuccin-mocha |
| `dracula` | Dracula | dark | dracula |
| `everforest` | Everforest | dark | everforest |
| `grafito` | Grafito | dark | dracula |
| `flexoki-light` | Flexoki Light (Omarchy's) | **light** | default |
| `gruvbox` | Gruvbox | dark | gruvbox |
| `lupine` | Lupine (Omarchy's) | **light** | default |
| `matte-black` | Matte Black (Omarchy's, amber on black) | dark | basalt |
| `obsidian` | Obsidian (greyscale) | dark | basalt |
| `snow` | Snow (greyscale) | **light** | default |
| `srcery` | Srcery (blue and green on near black) | dark | gruvbox |
| `terminal-clasico` | Terminal Clásico (macOS Terminal "Basic" + classic Vim syntax) | **light** | vim |
| `terminal-clasico-oscuro` | Terminal Clásico Oscuro (same, black background + Vim dark syntax) | dark | vim |
| `tokyo-night` | Tokyo Night | dark | tokyonight |
| `white` | White (Omarchy's, black on white) | **light** | default |

## What a theme changes

`~/.config/themes/current` is a symlink to the active theme. What `wasdjy-theme` writes and when each app picks it up:

| App | File | Applies |
|---|---|---|
| Quickshell | reads `themes/current/theme.json` | immediately |
| Hyprland | `hypr/config/theme.lua` | immediately |
| Ghostty | `ghostty/themes/current` | immediately |
| Neovim | shared `tema` colorscheme (also used by `lazyvim`): mini.hues from `ui.bg`/`ui.fg`, syntax from `nvimColors.syn`, and the whole UI (line numbers, cursorline, selection, menus, floats, statusline, search, diagnostics, diff) from the theme's `ui`/`term` palette, optionally overridden by `nvimColors.ui`; sent to running instances over their socket | immediately |
| Background | asked from `wasdjy-background` | immediately |
| btop | `btop/themes/current.theme` | next launch |
| GTK | `gtk-3.0/gtk.css`, `gtk-4.0/gtk.css` | next launch of the app |
| Qt / KDE | `qt6ct/colors/current.conf`, `kdeglobals` | next launch of the app |
| fzf | `themes/current-env.sh` (sourced by `~/.bashrc`) | new terminals |
| fastfetch | `fastfetch/themed/pepe-*.txt` | new terminals |
| hyprlock | `hypr/hyprlock-colors.conf` | next lock (fallback only) |

Generated files start with `Generado por wasdjy-theme`: don't edit them, edit the theme's `theme.json` and run `wasdjy-theme --reapply`.
The login screen (ReGreet, macOS-style dark gray) and Plymouth ("sobrio") are outside the theme system.

## Create your own theme

1. Copy a shipped theme: `cp -r ~/.config/themes/basalt ~/.config/themes/my-theme`
2. In `my-theme/theme.json`, change `name` (what the picker shows) and the colors. Add `"light": true` for a light theme (it decides light or dark GTK, icons and Qt).
3. Open Super+T and pick it (the list is read when `qs` starts: restart it if the new theme is missing).
4. After later edits to the active theme: `wasdjy-theme --reapply`.

`theme.json` sections:

| Section | What for | Programs |
|---|---|---|
| `ui` | Bar, panels, OSD, lock screen | Quickshell, hyprlock |
| `hypr` | `border` (gradient of 2+ colors), `inactive` (accepts `#rrggbbaa`), `group` | Hyprland |
| `term` | Background, text, cursor, selection and the 16 ANSI colors (`colors[0..15]`) | Ghostty, btop, fzf, starship |
| `gtk` | Windows, header bars, cards and accent | GTK3/GTK4 apps |
| `nvim` | Neovim colorscheme name | Neovim |
| `nvimColors.syn` | Syntax colors; without them the Neovim theme is almost gray | Neovim |
| `nvimColors.ui` | Optional overrides of Neovim interface colors | Neovim |
| `light` | `true` for light themes | wasdjy-config |

Colors are `#rrggbb`; only `hypr.*` accepts `#rrggbbaa`. Each section is explained in full in [`.config/themes/README.md`](../.config/themes/README.md).

## Font

The monospace font is separate from the color theme: it isn't in `theme.json` and doesn't change when you switch themes. Pick it from a terminal:

```sh
wasdjy-font                  # list installed Nerd Fonts (* = current)
wasdjy-font "<family>"       # apply one
wasdjy-font --sizes          # sizes, as JSON lines
wasdjy-font --size 11|12|13|14|16
```

The font applies at once to Ghostty and to the titlebars, and is saved in `~/.local/state/font`. The Quickshell UI (Inter) keeps its own font.

The terminal font size is saved in `~/.local/state/font-size`. Until you choose one, Ghostty's default (12) is used. A `font-size` line in `~/.config/ghostty/user.ghostty` wins over it.

## Window gaps

The space between windows: `wasdjy-gaps none|small|large`. With no argument it prints the current one (`small` by default). It applies at once and is saved in `~/.local/state/gaps`. Gaps set in `hypr/config/user.lua` win.

![Tiling with no gaps](../screenshots/gaps-none.png)

![Tiling with large gaps](../screenshots/gaps-large.png)

## Backgrounds

Every theme can ship its own wallpapers in `~/.config/themes/<theme>/backgrounds/` (`jpg`, `jpeg`, `png`, `webp`, `bmp`, `gif`). The default "Pepes" meadow wallpaper (`pepes`) is always appended at the end of the list. It has a night version for dark themes and a day version for light themes (`"light": true`). Every theme ships a Pepes wallpaper in its own colors, which is its default.

```sh
wasdjy-background              # list: name, path, 1 if active
wasdjy-background foo.jpg      # set a background by file name ("pepes" for the default)
wasdjy-background --next       # next one
wasdjy-background --path       # path of the active one
wasdjy-background --add        # create and open the theme's backgrounds/ folder
```

**Add wallpapers**: `wasdjy-background --add` creates and opens the current theme's `backgrounds/` folder; drop images in.

The choice is remembered per theme in `~/.local/state/theme-backgrounds`. With nothing chosen (or if the chosen file is gone), the first one in the list is used.

## Customize

- Your own theme folders in `~/.config/themes/` survive updates; edits to a shipped theme don't. See [Customizing](customizing.md).
- Font, size, gaps and backgrounds are saved under `~/.local/state/` and survive updates.
- Gaps in `hypr/config/user.lua` and `font-size` in `~/.config/ghostty/user.ghostty` override the commands.

## Related

- [Layouts](modes.md): tiling, scrolling and desktop mode; the light/dark choice follows the theme.
- [Bar and launcher](bar.md)
- [Terminal](terminal.md): Ghostty, Neovim and btop pick up the theme.
- [Keybindings](keybindings.md)
- [Customizing](customizing.md)

## If something doesn't work

- `There is no theme "x"`: use the folder name from `wasdjy-theme` with no argument.
- Your theme isn't in the picker: it needs a `theme.json` in its folder.
- Your edits to `theme.json` aren't visible: run `wasdjy-theme --reapply`.
- GTK, Qt or btop still show the old colors: they update on their next launch.
- A font isn't listed by `wasdjy-font`: only installed monospace Nerd Fonts are shown.
