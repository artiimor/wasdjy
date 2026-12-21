local classic = false
local ok, mod = pcall(dofile, vim.fn.expand("~/.config/nvim/lua/tema/clean_vim.lua"))
if ok then classic = mod.active() end

return {
  { "nvim-lualine/lualine.nvim", enabled = not classic },
  { "akinsho/bufferline.nvim",   enabled = not classic },
  { "folke/noice.nvim",          enabled = not classic },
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
