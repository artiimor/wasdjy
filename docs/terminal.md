# Terminal

The terminal is Ghostty with a bash prompt from starship, a small Neovim built on mini.nvim, and themed btop, fzf and fastfetch. Ghostty, btop, fzf and Neovim take their colors from the active [color theme](themes.md) and update when you change it.

- [Open it](#open-it)
- [Ghostty](#ghostty)
- [Shell: bash, starship, eza, bat, fzf](#shell-bash-starship-eza-bat-fzf)
- [Neovim](#neovim)
- [btop](#btop)
- [fastfetch](#fastfetch)
- [micro](#micro)
- [How each piece follows the theme](#how-each-piece-follows-the-theme)
- [Customize](#customize)
- [Related](#related)
- [If something doesn't work](#if-something-doesnt-work)

## Open it

**Super+Enter** opens a terminal (Ghostty). From a launcher or another shell: `ghostty`. Then run `fastfetch`, `nvim` or `btop`.

![Ghostty running fastfetch with the wasdjy ASCII logo](../screenshots/terminal-fastfetch.png)

## Ghostty

Config: `~/.config/ghostty/config.ghostty`. What it sets:

- `theme = current`: the colors file `~/.config/ghostty/themes/current`, written by `wasdjy-theme`. Open terminals update at once.
- Opaque background, 16 px / 10 px padding between the text and the window edge.
- **Alt+H** / **Alt+L**: previous / next tab (Tab and Ctrl are left to Neovim).
- **Shift+Insert** pastes the clipboard (Super+V sends it), and closing a window never asks for confirmation.
- The tab bar uses the theme's background and text (`window-theme = ghostty`).
- The font and size come from `~/.config/ghostty/font.ghostty`, written by `wasdjy-font` (**Super+T**, Font tab). Without a chosen font, Ghostty's default is used.

## Shell: bash, starship, eza, bat, fzf

`~/.bashrc` sets up:

- **Prompt**: [starship](https://starship.rs) (`~/.config/starship.toml`), on one line: folder, git branch and status, language, command duration, then `❯`. It uses ANSI colors, so it follows the theme's palette.
- **History**: 10,000 lines in memory, 20,000 in the file, no duplicates, shared between terminals.
- **eza** (if installed) replaces `ls`:

  | Command | Runs |
  |---|---|
  | `ls` | `eza --group-directories-first` |
  | `ll` | `eza -l --group-directories-first --git --no-user --time-style=relative` |
  | `la` | `ll -a` |
  | `tree` | `eza --tree --level=2` |

- **bat** (if installed): `cat` is `bat --paging=never --style=plain`. `BAT_THEME` is `ansi`, so it uses the terminal palette.
- **fzf** (if installed): **Ctrl+R** history, **Ctrl+T** files, **Alt+C** folders. Colors come from `~/.config/themes/current-env.sh`, generated from the theme.

![Starship prompt with eza, bat and fzf in action](../screenshots/terminal-shell.png)

## Neovim

`nvim` is a sober setup built on [mini.nvim](https://github.com/nvim-mini/mini.nvim), made for small windows (tiled terminals). Plugins are managed with `vim.pack` (Neovim 0.12): mini.nvim, nvim-lspconfig and nvim-treesitter. Config: `~/.config/nvim/init.lua`.

![Neovim with the mini.nvim setup editing a file](../screenshots/terminal-nvim.png)

What you get:

- Absolute line numbers, a single global statusline (mini.statusline), `clipboard = unnamedplus`, mouse on, undo file. In windows narrower than 70 columns the numbers and sign column are hidden.
- Autosave one second after you leave Insert mode or change text (named files only), and **Ctrl+S** saves.
- LSP for `clangd`, `ruby_lsp` and `lua_ls` (reusing the language servers from the LazyVim setup's mason folder if it exists, else the system ones). Treesitter parsers are installed on first start (needs the `tree-sitter` CLI).
- mini modules: icons, notify, pick, files, completion, snippets, pairs, surround, ai, comment, move, diff, git, cursorword, indentscope, trailspace, bracketed, sessions, bufremove and clue (a popup that lists the keys after `<Space>`, `g`, `[`, `]`, `z` and so on).

Main keys (leader is **Space**):

| Keys | Action |
|---|---|
| `<Space><Space>` / `<Space>ff` | Find files |
| `<Space>/` / `<Space>fg` | Live grep |
| `<Space>,` / `<Space>fb` | Buffers |
| `<Space>fr`, `fh`, `fk`, `fd`, `fs` | Recent files, help, keymaps, diagnostics, symbols |
| `<Space>e` / `<Space>E` | File explorer (toggle) at the current file / at the working directory |
| `gd`, `gr` | Go to definition, references |
| `<Space>ca`, `cr`, `cf`, `cd` | Code action, rename, format, line diagnostic |
| `<Space>gg`, `gd`, `gb`, `gr`, `gs` | lazygit, diff overlay, blame, revert hunk, stage hunk |
| `Shift+H` / `Shift+L` | Previous / next buffer |
| `<Space>bd` | Close buffer |
| `Ctrl+H/J/K/L` | Move between windows |
| `<Space>qq` | Quit all |

### Colors: mini.hues from the theme

The `tema` colorscheme (`~/.config/nvim/colors/tema.lua`) is generated at start-up by [mini.hues](https://github.com/nvim-mini/mini.nvim) from the active theme's `ui.bg` and `ui.fg` in `~/.config/themes/current/theme.json`. It applies the theme's syntax colors (`nvimColors.syn`) when present, paints the UI (numbers, menus, floats, statusline, search, diagnostics) with the theme's palette, and keeps the background transparent so Ghostty's shows through.

When you change theme, `wasdjy-theme` reloads every open Neovim through its socket, and Neovim also re-reads the theme when it regains focus. With "Increase contrast" on, Neovim reads the boosted theme instead (`~/.local/state/increased-contrast.json`).

To try a theme without applying it: `TEMA_THEME_JSON=~/.config/themes/<theme>/theme.json nvim`.

### `lazyvim`

`lazyvim` is a bash function that runs `NVIM_APPNAME=nvim-lazyvim nvim`: a full [LazyVim](https://www.lazyvim.org) setup in `~/.config/nvim-lazyvim`, with its own data. It loads the same `tema` colorscheme, so both editors always match the theme.

### Your own settings

`~/.config/nvim/lua/user.lua` is loaded at the end of `init.lua` and is never overwritten by an update. Example: `vim.o.wrap = true`.

## btop

`btop` uses the theme `current` (`color_theme = "current"` in `~/.config/btop/btop.conf`), the file `~/.config/btop/themes/current.theme` written by `wasdjy-theme`. The theme background is off, so the terminal background shows through. btop reads the file when it starts: reopen it after a theme change.

![btop with the active theme's colors](../screenshots/terminal-btop.png)

## fastfetch

`fastfetch` is not started when you open a terminal: run it by hand. Config: `~/.config/fastfetch/config.jsonc`. It shows the wasdjy logo, then user and host, OS, kernel, window manager, terminal, shell, packages, CPU, GPU, memory, disk, battery, uptime and the 16 terminal colors.

The logo is ASCII art of the wasdjy emblem in `~/.config/fastfetch/logo.txt` (white and cyan, 24-bit color). It is generated from the SVG by `~/.config/fastfetch/logo.py`:

```sh
python3 ~/.config/fastfetch/logo.py          # density ramp  .:-=+*#%@  (default)
python3 ~/.config/fastfetch/logo.py blocks   # half blocks
```

It needs `rsvg-convert`. The labels and separators in the output use the terminal's ANSI colors, so they follow the theme.

## micro

`micro` is configured with the `catppuccin-macchiato` color scheme (`~/.config/micro/settings.json`, scheme in `~/.config/micro/colorschemes/`). It is fixed: it does not follow the theme.

## How each piece follows the theme

| Piece | What changes | When |
|---|---|---|
| Ghostty | `ghostty/themes/current`, tab bar | Instantly, open windows included |
| Shell prompt, `ls`, bat | ANSI colors from the terminal palette | Instantly (they use Ghostty's palette) |
| fzf | `~/.config/themes/current-env.sh` (`FZF_DEFAULT_OPTS`) | New shells |
| btop | `btop/themes/current.theme` | Next time you open it |
| Neovim and `lazyvim` | `tema` colorscheme (mini.hues) | Instantly, open instances included |
| fastfetch | ANSI colors for labels (logo is fixed) | Next run |
| micro | Fixed `catppuccin-macchiato` | Never |

## Customize

Update-safe files (never overwritten by `wasdjy-update`, see [customizing](customizing.md)):

- `~/.config/ghostty/user.ghostty`: loaded after `config.ghostty`, so it wins. To use another font family here, first set `font-family = ""`, otherwise it becomes a fallback of the font chosen with `wasdjy-font`.
- `~/.config/nvim/lua/user.lua`: Neovim.

Everything else (`.bashrc`, `starship.toml`, `btop.conf`, `fastfetch/`, `nvim/init.lua`) is replaced on update; the old copy goes to the backup. Edit the repo copy in `~/.local/share/wasdjy` if you want a change to stay.

## Related

- [Themes, fonts and backgrounds](themes.md)
- [Customizing](customizing.md)
- [Keybindings](keybindings.md)

## If something doesn't work

- **No icons in the prompt or `ll`**: pick a Nerd Font with **Super+T**, Font tab (`wasdjy-font`).
- **btop keeps the old colors**: close and reopen it.
- **Neovim colors look wrong after a theme change**: focus another window and back, or restart `nvim`.
- **`lazyvim` or `nvim` can't find a language server**: install it on the system (for example `clangd`, `lua-language-server`).
- **fastfetch logo is empty**: regenerate it with `python3 ~/.config/fastfetch/logo.py` (needs `rsvg-convert`).
