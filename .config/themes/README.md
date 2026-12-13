# Color themes

Every folder with a `theme.json` is a theme. `current` is a link to the active one.

- Switch themes: **Super+T**, or `wasdjy-theme <folder>`
- List the themes: `wasdjy-theme`
- After editing the active theme's `theme.json`: `wasdjy-theme --reapply`

## Creating a new one

1. Copy a folder: `cp -r basalt my-theme`
2. Change `name` (what the picker shows) and the colors in `theme.json`
3. Pick it with Super+T

## What each part of theme.json is for

| Section | What for | Programs |
|---|---|---|
| `ui` | Bar, panels, OSD, lock screen | Quickshell, hyprlock |
| `ui.launcherBg` / `ui.launcherSel` | Background of the launcher, panels and theme cards, and their selected or hovered row | Quickshell |
| `ui.border` | Thin border (used at 25 % in the OSD and dialogs) | Quickshell |
| `hypr.border` | Gradient of the active window border (2 or more colors) | Hyprland |
| `hypr.inactive` | Border of inactive windows, accepts transparency `#rrggbbaa` | Hyprland |
| `hypr.group` | Border of window groups | Hyprland |
| `term` | Background, text, cursor, selection and the 16 ANSI colors (`colors[0..15]`) | Ghostty, btop, fzf, starship |
| `gtk` | Windows, header bars, cards and accent | GTK3/GTK4 apps |
| `nvim` | Colorscheme name: `catppuccin-mocha`, `catppuccin-latte`, `tokyonight`, `gruvbox`, `everforest`, `dracula` | Neovim |
| `nvimColors.syn` | Syntax colors (string, fun, keyword, comment...) of the "tema" colorscheme; without them mini.hues is almost gray. Every theme has them, taken from its original palette | Neovim |
| `nvimColors.ui` | Optional: overrides interface colors of "tema" (see below) | Neovim |
| `light` | `true` for light themes (without it, dark): decides light or dark GTK (see below) | wasdjy-config |

When the change shows up: Quickshell, Hyprland, Ghostty and open Neovims
(wasdjy-theme sends them `background` and the colorscheme through their socket) right away; btop
and GTK and Qt apps when reopened; fzf and fastfetch (the Pepe, tinted with the
accent) in new terminals; hyprlock on the next lock.

Outside the themes: ReGreet (macOS-style dark gray) and Plymouth ("sobrio"). The lock
screen keeps the night Pepe.

## Backgrounds

As in Omarchy, each theme can bring its backgrounds in `<theme>/backgrounds/`
(jpg, png, webp...). `wasdjy-background` lists them (plus the usual Pepes),
**Super+Ctrl+Shift+B** moves to the next one and `wasdjy-background --add` opens the
folder to drop images into. One is remembered per theme;
with none chosen, the first (the Pepes if the theme has none).

## Font

The monospace font is separate from the theme: it isn't in `theme.json` and doesn't
change when switching themes or with `--reapply`. Pick it with `wasdjy-font "<family>"` (`wasdjy-font` alone
lists the installed monospace Nerd Fonts, one per family). It's saved in
`~/.local/state/font` and wasdjy-font writes `ghostty/font.ghostty` and
`hypr/font.conf` (hyprbars, with the "Propo" variant if it exists). With
none chosen, each program keeps its own: Ghostty's default and JetBrains
Mono in hyprbars. The Quickshell interface and hyprlock keep theirs.

The terminal's font size is also separate from the theme: `wasdjy-font --size 11|12|13|14|16`,
saved in `~/.local/state/font-size` and
written to `ghostty/font.ghostty` too.

## Light themes

`catppuccin-latte`, `snow`, `terminal-clasico`, `flexoki-light`, `lupine` and `white` are light (`"light": true`), with the 16
ANSI colors of their original palettes (`snow`, all grays; `terminal-clasico`, Terminal.app "Basic" with Vim's `default` syntax, darkened to read on its window-grey background; `flexoki-light`, `lupine` and `white`, Omarchy's palettes, MIT). In light themes wasdjy-theme doesn't use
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

`nvimColors.ui` (optional) overrides any of these keys: `panel` (menus,
floats, statusline), `sel`, `cursorline`, `visual`, `nontext` and `special` (default
`ui.muted`), `whitespace` (default `ui.accentDim`), `linenr` (line numbers), `border`, `dim`, `accent`, `accent2`, `muted`, `red`, `yellow`, `ok`,
`info`, `hint`. To try a theme without switching the active one:
`TEMA_THEME_JSON=~/.config/themes/snow/theme.json nvim`. Line numbers are
black in light themes and white in dark ones, unless `nvimColors.ui.linenr` says otherwise.

## Desktop

2 px borders, 4 px corners, opaque windows with the default shadow; hyprbars in the theme color
with wasdjy-font's font (JetBrains Mono), 28 px; Papirus-Dark icons (Papirus-Light with a light
theme) with folders in the theme's color; Qt (qt6ct) with Fusion and the theme colors
(`current.conf`). Workspaces are tiling by default;
Super+Alt+D cycles one: tiling, floating, scrolling.

A light theme sets GTK `adw-gtk3` + `prefer-light` (with the theme's `gtk.css`) and
Papirus-Light icons; Qt, Hyprland, hyprbars and the bar already follow the theme.

Also: macOS cursor (black), keyd (Alt/Super swapped, HHKB untouched), Super+Space
= app launcher, `QT_QPA_PLATFORMTHEME=qt6ct`, window rules, etc.

## Folder color

The folders take the Papirus color closest to `ui.accent` (`lib/folders.py`). To force
another one, add `"folders": "<color>"` to the theme.json (`blue`, `violet`, `grey`, `paleorange`...).
