# Neovim

Two setups, both colored by the active [theme](themes.md).

| Command | Setup | Config |
|---|---|---|
| `nvim` | Full [LazyVim](https://www.lazyvim.org) | `~/.config/nvim-lazyvim` |
| `minivim` | Small setup on [mini.nvim](https://github.com/nvim-mini/mini.nvim), for tiled terminals | `~/.config/nvim` |

Both commands are bash functions from `~/.bashrc`. A plain `nvim` started from outside an interactive shell uses
`~/.config/nvim`, the small setup. Plugins are installed on the first start.

![Neovim editing a file](../screenshots/terminal-nvim.png)

## Classic look

Both setups look like plain Vim: no statusline, `-- INSERT --` at the bottom, `~` after the end of the file and git
signs in the margin. LazyVim also hides indent guides and the floating command line.

To get the full interface back, start with `TEMA_NO_CLASSIC=1`.

## minivim

Leader is **Space**. A popup lists the keys after `<Space>`, `g`, `z` and others.

| Keys | Action |
|---|---|
| `<Space><Space>`, `<Space>ff` | Find files |
| `<Space>/`, `<Space>fg` | Search in files |
| `<Space>,`, `<Space>fb` | Open buffers |
| `<Space>fr`, `fh`, `fk`, `fd`, `fs` | Recent files, help, keymaps, diagnostics, symbols |
| `<Space>e`, `<Space>E` | File explorer at the current file / working directory |
| `gd`, `gr` | Go to definition, references |
| `<Space>ca`, `cr`, `cf`, `cd` | Code action, rename, format, line diagnostic |
| `<Space>gg`, `gd`, `gb`, `gr`, `gs` | lazygit, diff overlay, blame, revert change, stage change |
| `Shift+H`, `Shift+L` | Previous / next buffer |
| `<Space>bd` | Close buffer |
| `Ctrl+H/J/K/L` | Move between windows |
| `Ctrl+S` | Save |
| `<Space>qq` | Quit all |

- Files are saved one second after you leave Insert mode or change text.
- Line numbers and the sign column are hidden in windows narrower than 70 columns.
- Language servers: `clangd`, `ruby_lsp` and `lua_ls`, taken from LazyVim's mason folder if present, else from the
  system.
- Treesitter parsers are installed on first start (needs the `tree-sitter` CLI).

## LazyVim additions

The standard LazyVim keys apply. On top of it:

| What | Detail |
|---|---|
| Extras | Claude Code, Ruby, clangd and debugging (DAP) |
| Autosave | One second after a change |
| Diffs | `<Space>gd` inline diff; `<Space>gv` all changes, `<Space>gV` file history, `<Space>gq` close |
| Changed defaults | No relative numbers, no inlay hints, no format on save for Ruby |

## Colors

The `tema` colorscheme is built from the theme's `theme.json` with mini.hues. Open editors reload when you change
theme, and again when they regain focus. The background is transparent. The theme keys are listed in
[Themes](themes.md#neovim-colors).

## Customize

- `minivim`: `~/.config/nvim/lua/user.lua` is loaded last and never overwritten. It also holds the line that turns
  on its classic look.
- LazyVim: add your own files under `~/.config/nvim-lazyvim/lua/plugins/`. Updates keep added files but replace the
  shipped ones.

## Troubleshooting

| Problem | What to do |
|---|---|
| Colors look wrong after a theme change | Focus another window and back, or restart Neovim. |
| No language server | Install it on the system, for example `clangd` or `lua-language-server`. |
