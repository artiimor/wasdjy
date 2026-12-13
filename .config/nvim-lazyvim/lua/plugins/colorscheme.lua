-- "tema" colorscheme (colors/tema.lua): the same as the small Neovim, loaded
-- from ~/.config/nvim/colors/tema.lua (mini.hues from
-- ~/.config/themes/current/theme.json, transparent background for kitty). When the
-- theme changes, wasdjy-theme calls MiniThemeReload() over the socket and it reloads by itself.
-- The other colorschemes are still installed to use by hand (:colorscheme ...);
-- the theme's "nvim" field is only used if ~/.config/nvim/colors/tema.lua is missing.

-- theme.json with the small Neovim's shared reader (by absolute path: the
-- LazyVim runtimepath doesn't include ~/.config/nvim/lua); without it, {} (dark, no tweaks)
local okm, theme_mod = pcall(dofile, vim.fn.expand("~/.config/nvim/lua/tema/theme.lua"))
local theme = okm and theme_mod.read() or {}

-- Light or dark depending on the theme ("light": true in theme.json), before loading the
-- colorscheme: gruvbox, everforest and tokyonight pick their variant with this
vim.o.background = theme.light and "light" or "dark"

return {
  -- standalone mini.hues (LazyVim doesn't ship the whole mini.nvim); requested by colors/tema.lua
  { "nvim-mini/mini.hues", lazy = true },
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = true, -- only the fallback of colors/tema.lua; lazy.nvim loads it on request
    opts = {
      flavour = "mocha",
      transparent_background = true,
    },
  },
  {
    "folke/tokyonight.nvim",
    opts = {
      style = "night",
      transparent = true,
    },
  },
  {
    "ellisonleao/gruvbox.nvim",
    lazy = true,
    opts = {
      transparent_mode = true,
    },
  },

  {
    "neanias/everforest-nvim",
    main = "everforest",
    lazy = true,
    opts = {
      background = "medium",
      transparent_background_level = 1,
    },
  },

  {
    "Mofiqul/dracula.nvim",
    lazy = true,
    opts = {
      transparent_bg = true,
    },
  },

  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "tema",
    },
  },
}
