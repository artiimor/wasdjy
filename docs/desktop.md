# The desktop: profiles, themes and desktop mode

- [Desktop profiles: Mac mode / Normal mode](#desktop-profiles-mac-mode--normal-mode)
- [Desktop mode (floating workspaces)](#desktop-mode-floating-workspaces)
- [Color themes](#color-themes) · [Font](#font) · [Increase contrast](#increase-contrast)
- [Backgrounds](#backgrounds)
- [First-run welcome](#first-run-welcome)

## Desktop profiles: Mac mode / Normal mode

**Super+Shift+T** opens the "Config" menu with *Mac mode* and *Normal mode* (the active one has a check mark). From a terminal:

```sh
wasdjy-config mac       # Mac mode (Mac light if the color theme is light)
wasdjy-config default   # Normal mode (also accepts "normal")
wasdjy-config           # list the profiles (* = active)
wasdjy-config --reapply # re-apply the current one
```

It applies in a couple of seconds without logging out: reloads Hyprland, restarts Quickshell and rewrites the GTK, Qt
and KDE icon/style settings. Apps that are already open pick up new icons and Qt style when reopened.

| | Mac mode (`mac`) | Normal mode (`default`) |
|---|---|---|
| Bar and notifications | macshell: macOS-style top bar, control center, notification center | Quickshell bar, notifications and notification center from this repo |
| System menu | "System" popup in the bar: Software Update…, Doctor…, Install apps…, Appearance Settings…, Power… | Super+M: Update, Doctor, Install apps, Style ›, Layout › (Tiling, Floating or Scrolling on every workspace), Welcome, Power › |
| Super+Space | Spotlight (macshell): apps, calculator and files | App launcher |
| Super+M | macshell's Appearance window | System menu |
| Super+Esc / Super+A | macshell power menu / control center | Power menu / notification center |
| Super+B | not bound (the bar belongs to macshell) | Show / hide the top bar |
| Windows | 2 px borders, 4 px corners, opaque; no shadow | 2 px borders, 4 px corners, opaque; default shadow |
| Titlebars (hyprbars) | macOS gray, Noto Sans, 32 px | Theme colors, the [chosen font](#font) (JetBrains Mono by default), 28 px, minimal buttons on the right |
| Icons (GTK, Qt, Dolphin) | Sur-Transparente (Sur with a light theme), folders in the theme's color | Papirus-Dark (Papirus-Light with a light theme), folders in the theme's color |
| Qt apps (qt6ct) | Breeze, `mac-dark` colors, Noto Sans | Fusion, colors from the active theme |
| Workspaces | All floating (desktop mode) | The layout chosen in the menu (tiling by default) |

Shared by both: the color theme, desktop mode, the rest of the [keybindings](keybindings.md), the macOS cursor, keyd and
Super+Shift+Space for the Quickshell app launcher. In Mac mode the color theme doesn't recolor Qt apps or the
titlebars (they keep the macOS gray), and the Quickshell menus, OSD, polkit dialog and dock copy macshell's look.

### Light and dark: `mac-light`

Light or dark is decided by the **color theme** (`"light": true` in its `theme.json`), not by the profile:

- In Mac mode, a light theme switches to the internal profile **`mac-light`**: light macshell and titlebars (fixed colors, those of
  `mac-claro-contraste`: graphite accent, whatever the light theme), Sur icons,
  light GTK (`adw-gtk3` + `prefer-light` with a fixed light `gtk.css` that `wasdjy-theme` doesn't overwrite) and the
  `mac-light` Qt colors. A dark theme switches back to `mac`. `wasdjy-theme` does this automatically when you change
  themes, and `wasdjy-config mac` with a light theme already saves `mac-light`. `wasdjy-config mac-light` forces it by hand
  until the next theme change or `--reapply`.
- In Normal mode, a light theme makes GTK light (`adw-gtk3` + `prefer-light`, with the theme's `gtk.css`) and uses
  Papirus-Light icons; everything else already takes the theme's colors.

### Where it's stored, and macshell

The active profile is saved in `~/.local/state/desktop-profile` and read by `hypr/config/profile.lua` and
`quickshell/shell.qml`. Without that file the default is `mac`.

**macshell** is a standalone Quickshell config in `.config/quickshell/macshell/` (started with `qs -p`). Its icons are
`Sur` and `Sur-Transparente` (in `.local/share/icons`), built on top of WhiteSur (`whitesur-icon-theme`).
If `~/.config/quickshell/macshell/shell.qml` is missing, `mac` / `mac-light` behave exactly like `default`.

## Desktop mode (floating workspaces)

- Each workspace is **tiling**, **floating** (desktop mode) or **scrolling** (Hyprland's scrolling layout).
  **Super+Alt+D** cycles the current one: tiling → floating → scrolling → tiling. In Mac mode every numbered
  workspace starts floating; in Normal mode they start with the layout chosen in the system menu (*Layout*; tiling by default;
  choosing one applies it to every workspace). Desktop-mode workspaces have their number inside a box in the bar;
  an icon after the workspaces shows the active one's layout.
- New windows open floating, centered, at 65% of the screen.
- The minimize titlebar button (left one in Normal mode, middle one in Mac mode) minimizes the window to `special:minimized`.
- **Dock**, like macOS's: pinned apps, then the running ones (a dot below the apps with windows on the workspace),
  a separator and the minimized windows. Icons grow under the mouse (magnification). Click a pinned app to launch
  it, an app to bring its window to the front (with several windows it cycles; on the active one it minimizes it),
  a minimized one to restore it. Right-click an icon for *Keep in Dock* / *Remove from Dock* (saved in
  `~/.local/state/dock-apps`). It auto-hides (hover the bottom edge) unless you turn off *Dock auto-hide* in Style
  (*Automatically hide and show the Dock* in Appearance Settings in Mac mode); then it stays shown and windows
  leave its space.
- **Snapping**: drop a window against the left or right edge for half the screen, or against the top to maximize.
  Dragging a half-screen window away restores its size. Double-clicking the titlebar toggles maximize.
- Moving a window to a tiling or scrolling workspace puts it back into tiling (windows that float because of a window rule stay floating).
- Each profile remembers its own exceptions in `~/.local/state/desktop-exceptions-mac` and
  `~/.local/state/desktop-workspaces-default`; open windows adapt when you switch profiles.
  The resulting lists of floating and scrolling workspaces are written to `~/.local/state/desktop-workspaces` and
  `desktop-scrolling` for Quickshell (any other workspace is tiling).

Code: [`desktopmode.lua`](../.config/hypr/config/desktopmode.lua) and
[`Dock.qml`](../.config/quickshell/modules/Dock.qml).

The titlebars come from `hyprbars` built with the five local patches
(`hyprbars-on-drag-end.patch` adds the drag hooks used by snapping, `hyprbars-hover-icon.patch` shows the button
symbol on hover, `hyprbars-resize-top-edge.patch` lets the top edge of the bar resize the window,
`hyprbars-separator.patch` adds `col.separator`, the line under the bar used by Increase contrast,
`hyprbars-square-hover.patch` adds the square highlight behind the button under the cursor), packaged as
`wasdjy-hyprbars` in the [wasdjy repo](install.md#the-wasdjy-repo) and rebuilt for each Hyprland version.
Without the plugin everything else still works, just without titlebars.

## Color themes

**Super+T** opens the theme menu, split into two tabs, **Dark** and **Light**, plus a third, **Font**
([font](#font)); it opens on the active theme's tab with that theme selected. Switch tabs by clicking, with
Tab / Shift+Tab or with ←/→. Each tab has its own search (just type; it is kept per tab), and fonts also match their
original name (e.g. "Cascadia" finds CaskaydiaCove). From a terminal:

```sh
wasdjy-theme              # list themes (* = active)
wasdjy-theme miami        # apply a theme (its folder name)
wasdjy-theme --reapply    # regenerate the current theme after editing its theme.json
```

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
| `terminal-clasico` | Terminal Clásico (macOS Terminal "Basic" + classic Vim syntax) | **light** | vim |
| `terminal-clasico-oscuro` | Terminal Clásico Oscuro (same, black background + Vim dark syntax) | dark | vim |
| `tokyo-night` | Tokyo Night | dark | tokyonight |
| `white` | White (Omarchy's, black on white) | **light** | default |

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

Generated files start with `Generado por wasdjy-theme`: don't edit them, edit the theme's `theme.json` and run `--reapply`.
The login screen (ReGreet, macOS-style dark gray) and Plymouth ("sobrio") are outside the theme system.

**Creating a theme**: copy a folder (`cp -r ~/.config/themes/miami ~/.config/themes/my-theme`), change `name` and the
colors in its `theme.json` (add `"light": true` for a light theme) and pick it with Super+T. A folder of your own
survives updates; edits to a shipped theme don't ([Customizing](customizing.md)).
The meaning of each `theme.json` section is documented in [`.config/themes/README.md`](../.config/themes/README.md).

### Font

The monospace font is separate from the color theme: pick it in the **Font** tab of Super+T (each row is written in
its font) or with `wasdjy-font "<family>"` (no argument lists the installed Nerd Fonts). It applies at once
to Ghostty and the hyprbars titlebars in Normal mode, and is saved in `~/.local/state/font`. The Quickshell UI
(Inter, or Noto Sans in Mac mode) keeps its own font. Details in [`.config/themes/README.md`](../.config/themes/README.md#font).

The terminal's font size is set with `wasdjy-font --size 11|12|13|14|16` (`wasdjy-font --sizes` lists them) and saved
in `~/.local/state/font-size`; until you choose one, Ghostty's default (12) is used. A `font-size` line in
`~/.config/ghostty/user.ghostty` wins over it.

### Window gaps

The space between windows: `wasdjy-gaps none|small|large` (no argument prints the current one; `small` by default).
It applies at once, to both profiles, and is saved in `~/.local/state/gaps`. Gaps set in `hypr/config/user.lua` win.

### Increase contrast

Like macOS's *Increase contrast*: window borders in the text color, pure black/white titlebar text, more marked
secondary text and bar borders in Quickshell (windows and panels are always opaque), GTK/libadwaita high contrast, and slightly stronger colors in the
terminals and Neovim. It works with any theme and both profiles.
In Mac mode with a light theme it also gets a macOS Terminal look: pure white terminal, segmented
Ghostty tabs, and bold left-aligned titles with dark grey buttons on every titlebar.
Toggle it from the **Increase Contrast** tile of the Control Center (Mac mode), the contrast button in the bar's Status
drawer, next to Keep awake (Normal mode; Night light is inside the brightness popup), the Style menu, or with `wasdjy-contrast on|ui|off|toggle|cycle` (no argument prints
`on`/`ui`/`off`). There are two modes: everything, or **interface only** (`ui`): floating window borders,
titlebars and Quickshell, leaving GTK apps, terminals, Neovim and tiled borders as without it. The buttons cycle
off → everything → interface only. It's saved in `~/.local/state/increased-contrast`. Details in
[`.config/themes/README.md`](../.config/themes/README.md#increase-contrast).

## Backgrounds

Like in Omarchy, every theme can ship its own wallpapers in `~/.config/themes/<theme>/backgrounds/`
(`jpg`, `jpeg`, `png`, `webp`, `bmp`, `gif`). The default "Pepes" meadow wallpaper is always appended at the end of the list.
It comes in two versions: a night one (`wallpaper-desktop.jpg`) for dark themes and a day one
(`wallpaper-desktop-day.jpg`) for light themes (`"light": true`).
Every theme ships a Pepes wallpaper in its own colors, which is its default: the night meadow in dark themes,
flat hills in light ones.

| Keys | Action |
|---|---|
| **Super+Ctrl+B** | Background picker with thumbnails for the current theme |
| **Super+Ctrl+Shift+B** | Next background of the current theme |

```sh
wasdjy-background              # list: name, path, 1 if active
wasdjy-background foo.jpg      # set a background by file name ("pepes" for the default)
wasdjy-background --next       # next one
wasdjy-background --path       # path of the active one
```

**Adding backgrounds**: choose **"＋ Add wallpapers…"** at the bottom of the Super+Ctrl+B picker; it creates and opens the
current theme's `backgrounds/` folder in the file manager, so you can drop images in. Or copy them there by hand.

The choice is remembered per theme in `~/.local/state/theme-backgrounds`. With nothing chosen (or if the chosen file
is gone), the first one in the list is used.

## First-run welcome

On the first login after a fresh install a small wizard walks through the color theme and the mode (Mac / Normal),
the language and the keyboard layout, the network (Wi-Fi / Bluetooth menus) and the basic shortcuts.
The theme applies at once and the mode when you press *Finish* (*Skip* and Esc keep the current one).
The layout applies at once (it rewrites `kb_layout`/`kb_variant` in `~/.config/hypr/config/inputs.lua`); the
language is saved in `~/.config/uwsm/env.d/locale` and applies from the next login. Once finished it creates
`~/.local/state/wasdjy/welcome` and doesn't show again (existing installs get that file from an update).
Open it again with *Welcome* in the system menu (**Super+M**; in Mac mode, the bar's System popup) or
`qs ipc call welcome open`.

```sh
wasdjy-welcome langs                      # languages: LANG, name, 1 if current
wasdjy-welcome layouts                    # layouts: layout, variant, name, 1 if current
wasdjy-welcome layout es                  # or: wasdjy-welcome layout us altgr-intl
wasdjy-welcome lang es_ES.UTF-8
```
