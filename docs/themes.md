# Themes, fonts and backgrounds

wasdjy has 24 color themes (8 of them light). One command recolors the bar, launcher, window borders, terminal, Neovim, GTK/Qt apps and the wallpaper at once. The monospace font, window gaps, *Increase contrast* and the wallpaper are separate settings that work with any theme.

![The same desktop in four different color themes](../screenshots/themes-collage.png)

## Contents

- [Open it](#open-it)
- [The theme picker](#the-theme-picker)
- [The themes](#the-themes)
- [What a theme changes](#what-a-theme-changes)
- [Create your own theme](#create-your-own-theme)
- [Font](#font)
- [Window gaps](#window-gaps)
- [Increase contrast](#increase-contrast)
- [Backgrounds](#backgrounds)
- [Customize](#customize)
- [Related](#related)
- [If something doesn't work](#if-something-doesnt-work)

## Open it

| What | Keys | Command |
|---|---|---|
| Theme picker (Dark / Light / Font tabs) | **Super+T** | `wasdjy-theme <folder>` |
| Font | Font tab of **Super+T** | `wasdjy-font "<family>"` |
| Window gaps, contrast, background | **Super+M** → Style (in Mac mode: the Appearance window) | `wasdjy-gaps`, `wasdjy-contrast` |
| Background picker | **Super+Ctrl+B** | `wasdjy-background` |
| Next background | **Super+Ctrl+Shift+B** | `wasdjy-background --next` |

## The theme picker

Super+T opens the picker on the active theme's tab, with that theme selected. It has three tabs: **Dark**, **Light** and **Font**. Switch tabs by clicking, with Tab / Shift+Tab or with the left/right arrows. Each tab has its own search: just type (it is kept per tab).

![Theme picker, Dark tab](../screenshots/theme-picker-dark.png)

![Theme picker, Light tab](../screenshots/theme-picker-light.png)

Pick a row with Enter or a click and the theme applies at once.

From a terminal:

```sh
wasdjy-theme              # list themes (* = active)
wasdjy-theme miami        # apply a theme (its folder name)
wasdjy-theme --reapply    # regenerate the current theme after editing its theme.json
```

## The themes

| Folder | Name | Type | Neovim colorscheme |
|---|---|---|---|
| `basalt` | Basalt | dark | basalt |
| `catppuccin-frappe` | Catppuccin Frappé | dark | catppuccin-frappe |
| `catppuccin-latte` | Catppuccin Latte | **light** | catppuccin-latte |
| `catppuccin-macchiato` | Catppuccin Macchiato | dark | catppuccin-macchiato |
| `catppuccin-mocha` | Catppuccin Mocha | dark | catppuccin-mocha |
| `dracula` | Dracula | dark | dracula |
| `everforest` | Everforest | dark | everforest |
| `grafito` | Grafito | dark | dracula |
| `flexoki-light` | Flexoki Light (Omarchy's) | **light** | default |
| `gruvbox` | Gruvbox | dark | gruvbox |
| `kanagawa-dragon` | Kanagawa Dragon | dark | kanagawa-dragon |
| `kanagawa-gris` | Kanagawa Gris | dark | kanagawa-dragon |
| `lupine` | Lupine (Omarchy's) | **light** | default |
| `mac-claro-contraste` | Mac Claro Contraste (installer default; macOS light with high contrast) | **light** | default |
| `matte-black` | Matte Black (Omarchy's, amber on black) | dark | basalt |
| `miami` | Miami night | dark | miami |
| `obsidian` | Obsidian (greyscale) | dark | basalt |
| `rose-pine` | Rosé Pine | dark | rose-pine |
| `rose-pine-dawn` | Rosé Pine Dawn | **light** | rose-pine-dawn |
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
| GTK | `gtk-3.0/gtk.css`, `gtk-4.0/gtk.css` (not in `mac-light`) | next launch of the app |
| Qt / KDE | `qt6ct/colors/current.conf`, `kdeglobals` | next launch of the app |
| fzf | `themes/current-env.sh` (sourced by `~/.bashrc`) | new terminals |
| fastfetch | `fastfetch/themed/pepe-*.txt` | new terminals |
| hyprlock | `hypr/hyprlock-colors.conf` | next lock (fallback only) |

Generated files start with `Generado por wasdjy-theme`: don't edit them, edit the theme's `theme.json` and run `wasdjy-theme --reapply`.
The login screen (ReGreet, macOS-style dark gray) and Plymouth ("sobrio") are outside the theme system.

## Create your own theme

1. Copy a shipped theme: `cp -r ~/.config/themes/miami ~/.config/themes/my-theme`
2. In `my-theme/theme.json`, change `name` (what the picker shows) and the colors. Add `"light": true` for a light theme (it decides light or dark Mac mode and GTK).
3. Open Super+T and pick it. It shows in the Dark or Light tab according to `light`.
4. After later edits to the active theme: `wasdjy-theme --reapply`.

`theme.json` sections:

| Section | What for | Programs |
|---|---|---|
| `ui` | Bar, launcher, notifications, OSD, lock screen | Quickshell, hyprlock |
| `hypr` | `border` (gradient of 2+ colors), `inactive` (accepts `#rrggbbaa`), `group` | Hyprland |
| `term` | Background, text, cursor, selection and the 16 ANSI colors (`colors[0..15]`) | Ghostty, btop, fzf, starship |
| `gtk` | Windows, header bars, cards and accent | GTK3/GTK4 apps |
| `nvim` | Neovim colorscheme name | Neovim |
| `nvimColors.syn` | Syntax colors; without them the Neovim theme is almost gray | Neovim |
| `nvimColors.ui` | Optional overrides of Neovim interface colors | Neovim |
| `light` | `true` for light themes | wasdjy-config |

Colors are `#rrggbb`; only `hypr.*` accepts `#rrggbbaa`. Each section is explained in full in [`.config/themes/README.md`](../.config/themes/README.md).

## Font

The monospace font is separate from the color theme: it isn't in `theme.json` and doesn't change when you switch themes. Pick it in the **Font** tab of Super+T (each row is written in its own font; searching also matches the original name, so "Cascadia" finds CaskaydiaCove) or from a terminal:

```sh
wasdjy-font                  # list installed Nerd Fonts (* = current)
wasdjy-font "<family>"       # apply one
wasdjy-font --sizes          # sizes, as JSON lines
wasdjy-font --size 11|12|13|14|16
```

![Theme picker, Font tab](../screenshots/theme-picker-font.png)

The font applies at once to Ghostty and to the titlebars in Normal mode, and is saved in `~/.local/state/font`. The Quickshell UI (Inter, or Noto Sans in Mac mode) keeps its own font.

The terminal font size is saved in `~/.local/state/font-size`. Until you choose one, Ghostty's default (12) is used. A `font-size` line in `~/.config/ghostty/user.ghostty` wins over it.

## Window gaps

The space between windows: `wasdjy-gaps none|small|large`. With no argument it prints the current one (`small` by default). It applies at once in both profiles and is saved in `~/.local/state/gaps`. Gaps set in `hypr/config/user.lua` win.

![Tiling with no gaps](../screenshots/gaps-none.png)

![Tiling with large gaps](../screenshots/gaps-large.png)

## Increase contrast

Like macOS's *Increase contrast*. It gives window borders in the text color, pure black/white titlebar text, stronger secondary text and bar borders in Quickshell, GTK/libadwaita high contrast, and slightly stronger colors in terminals and Neovim. It works with any theme and both profiles. In Mac mode with a light theme it also gives a macOS Terminal look: pure white terminal, segmented Ghostty tabs, and bold left-aligned titles with dark grey buttons on every titlebar.

Toggle it from the **Increase Contrast** tile of the Control Center (Mac mode), the contrast button in the bar's Status drawer (Normal mode), the Style menu, or the command:

```sh
wasdjy-contrast           # prints on, ui or off
wasdjy-contrast on        # everything
wasdjy-contrast ui        # interface only
wasdjy-contrast off
wasdjy-contrast toggle    # off <-> on
wasdjy-contrast cycle     # off -> on -> ui -> off
```

`ui` (interface only) affects floating window borders, titlebars and Quickshell, and leaves GTK apps, terminals, Neovim and tiled borders as without it. The state is saved in `~/.local/state/increased-contrast`.

## Backgrounds

Every theme can ship its own wallpapers in `~/.config/themes/<theme>/backgrounds/` (`jpg`, `jpeg`, `png`, `webp`, `bmp`, `gif`). The default "Pepes" meadow wallpaper (`pepes`) is always appended at the end of the list. It has a night version for dark themes and a day version for light themes (`"light": true`). Every theme ships a Pepes wallpaper in its own colors, which is its default.

![Background picker with thumbnails](../screenshots/backgrounds-picker.png)

```sh
wasdjy-background              # list: name, path, 1 if active
wasdjy-background foo.jpg      # set a background by file name ("pepes" for the default)
wasdjy-background --next       # next one
wasdjy-background --path       # path of the active one
wasdjy-background --add        # create and open the theme's backgrounds/ folder
```

**Add wallpapers**: choose **"＋ Add wallpapers…"** at the bottom of the Super+Ctrl+B picker. It creates and opens the current theme's `backgrounds/` folder in the file manager; drop images in. Or copy them there by hand.

The choice is remembered per theme in `~/.local/state/theme-backgrounds`. With nothing chosen (or if the chosen file is gone), the first one in the list is used.

## Customize

- Your own theme folders in `~/.config/themes/` survive updates; edits to a shipped theme don't. See [Customizing](customizing.md).
- Font, size, gaps, contrast and backgrounds are saved under `~/.local/state/` and survive updates.
- Gaps in `hypr/config/user.lua` and `font-size` in `~/.config/ghostty/user.ghostty` override the commands.

## Related

- [Modes](modes.md): Mac mode, Normal mode and desktop mode; the light/dark choice follows the theme.
- [Launcher](launcher.md): the Style submenu and system menu.
- [Terminal](terminal.md): Ghostty, Neovim and btop pick up the theme.
- [Keybindings](keybindings.md)
- [Customizing](customizing.md)

## If something doesn't work

- `There is no theme "x"`: use the folder name from `wasdjy-theme` with no argument.
- Your theme isn't in the picker: it needs a `theme.json` in its folder.
- Your edits to `theme.json` aren't visible: run `wasdjy-theme --reapply`.
- GTK, Qt or btop still show the old colors: they update on their next launch.
- A font isn't listed: only installed monospace Nerd Fonts are shown.
