-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

vim.keymap.set("n", "<leader>gd", function()
  local gs = require("gitsigns")
  gs.toggle_linehl()
  gs.toggle_deleted()
  gs.toggle_word_diff()
end, { desc = "Toggle inline diff" })
