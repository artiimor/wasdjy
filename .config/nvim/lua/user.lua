-- Your Neovim configuration. Loaded at the end of init.lua, so whatever you put
-- here wins, and install.sh doesn't overwrite this file if it already exists.
-- Example:
-- vim.o.wrap = true

-- Classic Vim look (all themes), shared with LazyVim
dofile(vim.fn.expand("~/.config/nvim/lua/tema/clean_vim.lua")).setup()
