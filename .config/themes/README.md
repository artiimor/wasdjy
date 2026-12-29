# Color themes

Every folder with a `theme.json` is a theme. `current` is a link to the active one.

- Switch themes: **Super+T**, or `wasdjy-theme <folder>`
- List the themes: `wasdjy-theme`
- After editing the active theme's `theme.json`: `wasdjy-theme --reapply`

## Creating a new one

1. Copy a folder: `cp -r srcery my-theme`
2. Change `name` (what the picker shows) and the colors in `theme.json`
3. Pick it with Super+T

## What each part of theme.json is for

| Section | What for | Programs |
|---|---|---|
| `ui` | Bar, panels, lock screen | Quickshell, hyprlock |
| `ui.launcherBg` / `ui.launcherSel` | Background of the launcher, panels and theme cards, and their selected or hovered row | Quickshell |
| `ui.border` | Thin border (used at 25 % in dialogs) | Quickshell |
| `hypr.border` | Gradient of the active window border (2 or more colors) | Hyprland |
| `hypr.inactive` | Border of inactive windows, accepts transparency `#rrggbbaa` | Hyprland |
| `hypr.group` | Border of window groups | Hyprland |
| `hypr.titlebar` | Floating window title bar, optional (default `ui.bg`) | hyprbars |
| `term` | Background, text, cursor, selection and the 16 ANSI colors (`colors[0..15]`) | Ghostty, btop, fzf, starship |
| `gtk` | Windows, header bars, cards and accent | GTK3/GTK4 apps |
| `nvim` | Colorscheme name: `catppuccin-mocha`, `catppuccin-latte`, `tokyonight`, `gruvbox`, `everforest`, `dracula` | Neovim |
| `nvimColors.syn` | Syntax colors (string, fun, keyword, comment...) of the "tema" colorscheme; without them mini.hues is almost gray. Every theme has them, taken from its original palette | Neovim |
| `nvimColors.base` | Optional: Neovim's own palette, used instead of `ui` (see below) | Neovim |
| `nvimColors.groups` | Optional: `{"<highlight group>": "#rrggbb"}`, text color of specific groups | Neovim |
| `nvimColors.ui` | Optional: overrides interface colors of "tema" (see below) | Neovim |
| `light` | `true` for light themes (without it, dark): decides light or dark GTK (see below) | wasdjy-theme |

When the change shows up: Quickshell, Hyprland, Ghostty and open Neovims
(wasdjy-theme sends them `background` and the colorscheme through their socket) right away; btop
and GTK and Qt apps when reopened; fzf and fastfetch (the Pepe, tinted with the
accent) in new terminals; hyprlock on the next lock.

Outside the themes: ReGreet (macOS-style dark gray) and Plymouth ("sobrio"). The lock
screen keeps the night Pepe.

## Backgrounds

As in Omarchy, each theme can bring its backgrounds in `<theme>/backgrounds/`
(jpg, png, webp...). `wasdjy-background` lists them (plus the usual Pepes),
**Super+Ctrl+Shift+B** moves to the next one. To add wallpapers, copy the images into
`~/.config/themes/<theme>/backgrounds/`. One is remembered per theme;
with none chosen, the first (the Pepes if the theme has none).

## Light themes

`catppuccin-latte`, `snow` and `classic-terminal` are light (`"light": true`), with the 16
ANSI colors of their original palettes (`snow`, all grays; `classic-terminal`, Terminal.app "Basic" with Vim's `default` syntax, darkened to read on its window-grey background). In light themes wasdjy-theme doesn't use
`colors[0]`/`colors[15]` for the selected row of fzf and btop (it uses
`term.selection_background` and `ui.fg`) nor for Qt's bevels (it computes them
from the buttons); dark themes are unchanged. Open Neovims get
`background=light|dark` along with the colorscheme, and the lock screen
(Quickshell and hyprlock) makes the text, clock included, almost white over the night background.

In the theme picker (Super+T) each card shows the theme's background image, name
and colors; click one to apply it. The list is read when `qs` starts, so restart
it to see a new theme.

## Neovim

The "tema" colorscheme (`nvim/colors/tema.lua`, the same in LazyVim) takes the whole
interface from the theme's palette, not just the syntax: line numbers, cursor
line, selection (`term.selection_background`), menus and floats
(`ui.launcherBg`, selected row `ui.launcherSel`, border `ui.border` at 25 %),
statusline, tabs, separators, search (`ui.accent`), diagnostics
(`ui.red`, `ui.yellow`, `ui.cyan`, `ui.accent2`, `ui.ok`) and diff. The background stays
transparent. If a background color matches the terminal's (`term.background`),
the next distinguishable one is used.

`nvimColors.base` (optional) separates the editor from the bar. It takes the
same keys as `ui` (`bg`, `fg`, `accent`, `muted`, `red`, `launcherBg`...), and
when present Neovim ignores `ui` entirely: a key missing from `base` comes from
mini.hues, not from `ui`. The easiest start is to copy the whole `ui` block into
it. The background you see is still the terminal's (`term.background`), since
Neovim's is transparent; the selection and cursor also come from `term`.

`nvimColors.ui` (optional) overrides any of these keys: `panel` (menus,
floats, statusline), `sel`, `cursorline`, `visual`, `nontext` and `special` (default
`ui.muted`), `whitespace` (default `ui.accentDim`), `linenr` (line numbers), `border`, `dim`, `accent`, `accent2`, `muted`, `red`, `yellow`, `ok`,
`info`, `hint`. To try a theme without switching the active one:
`TEMA_THEME_JSON=~/.config/themes/snow/theme.json nvim`. Line numbers are
black in light themes and white in dark ones, unless `nvimColors.ui.linenr` says otherwise.

## Desktop

2 px borders, 4 px corners, opaque windows with the default shadow; hyprbars in the theme color
with JetBrains Mono, 28 px; Papirus-Dark icons (Papirus-Light with a light
theme); Qt (qt6ct) with Fusion and the theme colors
(`current.conf`). Workspaces are tiling by default;
Super+Alt+D cycles one: tiling, floating, scrolling.

A light theme sets GTK `adw-gtk3` + `prefer-light` (with the theme's `gtk.css`) and
Papirus-Light icons; Qt, Hyprland, hyprbars and the bar already follow the theme.

Also: keyd (Alt/Super swapped, HHKB untouched), Super+Space
= app launcher, `QT_QPA_PLATFORMTHEME=qt6ct`, window rules, etc.
