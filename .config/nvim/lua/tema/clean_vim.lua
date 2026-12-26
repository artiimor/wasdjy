-- Classic Vim look, shared by minivim (~/.config/nvim) and LazyVim (~/.config/nvim-lazyvim).
-- Active with every theme (set TEMA_NO_CLASSIC=1 to get the full LazyVim/mini UI back): no statusline, git signs only, ~ at the end of the
-- buffer, -- INSERT --, pure black text. Both load it with dofile (LazyVim's runtimepath
-- doesn't include ~/.config/nvim/lua).
local M = {}

local function read()
  local f = io.open(vim.fn.expand("~/.config/themes/current/theme.json"))
  if not f then return {} end
  local ok, d = pcall(vim.json.decode, f:read("*a"))
  f:close()
  return ok and type(d) == "table" and d or {}
end

function M.active()
  return vim.env.TEMA_NO_CLASSIC == nil
end

function M.apply()
  if not M.active() then return end
  local light = read().light
  vim.o.laststatus = 0
  vim.o.showmode = true
  vim.o.cmdheight = 1
  vim.o.numberwidth = 4
  vim.opt.fillchars:append({ eob = "~" })
  vim.g.miniindentscope_disable = true
  vim.g.minicursorword_disable = true
  vim.g.minitrailspace_disable = true
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.api.nvim_win_get_config(win).relative == "" then
      vim.wo[win].signcolumn = "yes:1"
      vim.wo[win].cursorline = false
    end
  end
  -- light themes: pure black text; dark ones keep the theme's own foreground
  if light then
    vim.api.nvim_set_hl(0, "Normal", { fg = "#000000" })
    vim.api.nvim_set_hl(0, "MatchParen", { bg = "#00e5e5", bold = false })
    -- snacks dashboard: black logo and text, red keys
    for _, g in ipairs({ "Header", "Icon", "Desc", "File", "Dir", "Footer", "Special", "Title", "Terminal" }) do
      vim.api.nvim_set_hl(0, "SnacksDashboard" .. g, { fg = "#000000" })
    end
    vim.api.nvim_set_hl(0, "SnacksDashboardKey", { fg = "#c41a00" })
    vim.api.nvim_set_hl(0, "SnacksDashboardIcon", { fg = "#000000" })
    -- diffs: clearly different colors (green added, red removed, blue changed, strong blue text)
    vim.api.nvim_set_hl(0, "DiffAdd", { bg = "#a8e6a1" })
    vim.api.nvim_set_hl(0, "DiffDelete", { fg = "#8a0000", bg = "#f5a9a3" })
    vim.api.nvim_set_hl(0, "DiffChange", { bg = "#bcd6f7" })
    vim.api.nvim_set_hl(0, "DiffText", { fg = "#000000", bg = "#6aa6f0", bold = true })
    vim.api.nvim_set_hl(0, "Added", { fg = "#007a0d" })
    vim.api.nvim_set_hl(0, "Changed", { fg = "#0040c0" })
    vim.api.nvim_set_hl(0, "Removed", { fg = "#c41a00" })
    for _, g in ipairs({ "GitSignsAdd", "MiniDiffSignAdd" }) do vim.api.nvim_set_hl(0, g, { link = "Added" }) end
    for _, g in ipairs({ "GitSignsChange", "MiniDiffSignChange" }) do vim.api.nvim_set_hl(0, g, { link = "Changed" }) end
    for _, g in ipairs({ "GitSignsDelete", "MiniDiffSignDelete" }) do vim.api.nvim_set_hl(0, g, { link = "Removed" }) end
    for g, c in pairs({ GitSignsAddInline = "#6fcf66", GitSignsDeleteInline = "#ee7a72", GitSignsChangeInline = "#6aa6f0",
      GitSignsAddLnInline = "#6fcf66", GitSignsDeleteLnInline = "#ee7a72", GitSignsChangeLnInline = "#6aa6f0" }) do
      vim.api.nvim_set_hl(0, g, { bg = c })
    end
    -- gitsigns line highlights (<leader>gd) only have a text color by default: give them a background
    vim.api.nvim_set_hl(0, "GitSignsAddLn", { bg = "#a8e6a1" })
    vim.api.nvim_set_hl(0, "GitSignsChangeLn", { bg = "#bcd6f7" })
    vim.api.nvim_set_hl(0, "GitSignsDeleteLn", { bg = "#f5a9a3" })
    vim.api.nvim_set_hl(0, "GitSignsAddVirtLn", { bg = "#a8e6a1" })
    vim.api.nvim_set_hl(0, "GitSignsDeleteVirtLn", { fg = "#8a0000", bg = "#f5a9a3" })
    vim.api.nvim_set_hl(0, "GitSignsAddPreview", { bg = "#a8e6a1" })
    vim.api.nvim_set_hl(0, "GitSignsDeletePreview", { bg = "#f5a9a3" })
  else
    vim.api.nvim_set_hl(0, "MatchParen", { fg = "#000000", bg = "#00e5e5", bold = false })
  end
  vim.api.nvim_set_hl(0, "ModeMsg", { bold = true })
end

-- lazygit (<leader>gg) draws diffs with git's own colors (ANSI fg only, hard to tell apart on a
-- light theme): give added/removed lines a background. Only inside nvim (GIT_CONFIG_COUNT env),
-- never touches your global git config. Needs to be set before lazygit starts.
local function git_colors()
  if not read().light or vim.env.GIT_CONFIG_COUNT then return end
  local cfg = {
    { "color.diff.new", "#004d00 #a8e6a1" },
    { "color.diff.old", "#7a0000 #f5a9a3" },
    { "color.diff.meta", "#000000 bold" },
    { "color.diff.frag", "#8b5014 bold" },
  }
  vim.env.GIT_CONFIG_COUNT = tostring(#cfg)
  for i, kv in ipairs(cfg) do
    vim.env["GIT_CONFIG_KEY_" .. (i - 1)] = kv[1]
    vim.env["GIT_CONFIG_VALUE_" .. (i - 1)] = kv[2]
  end
end

function M.setup()
  git_colors()
  vim.api.nvim_create_autocmd({ "VimEnter", "BufWinEnter", "VimResized", "ColorScheme", "FocusGained" }, {
    callback = function() vim.schedule(M.apply) end,
  })
  M.apply()
end

return M
