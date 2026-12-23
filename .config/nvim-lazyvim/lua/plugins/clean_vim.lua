-- With every theme: no interface plugins (statusline, buffer tabs, floating
-- cmdline, indent guides), so it looks like plain Vim. Read at startup.
local classic = false
local ok, mod = pcall(dofile, vim.fn.expand("~/.config/nvim/lua/tema/clean_vim.lua"))
if ok then classic = mod.active() end

return {
  { "nvim-lualine/lualine.nvim", enabled = not classic },
  -- top bar with the open file(s): kept even in the classic look
  { "akinsho/bufferline.nvim", enabled = true },
  { "folke/noice.nvim", enabled = not classic },
  {
    "folke/snacks.nvim",
    opts = function(_, opts)
      if classic then
        opts.indent = { enabled = false }
        opts.scope = { enabled = false }
      end
    end,
  },
}
