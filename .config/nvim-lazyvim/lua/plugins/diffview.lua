return {
  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory", "DiffviewToggleFiles" },
    keys = {
      { "<leader>gv", "<cmd>DiffviewOpen<cr>",          desc = "Diffview (all changes)" },
      { "<leader>gV", "<cmd>DiffviewFileHistory %<cr>", desc = "Diffview: history of this file" },
      { "<leader>gq", "<cmd>DiffviewClose<cr>",         desc = "Close diffview" },
    },
    opts = {
      enhanced_diff_hl = true,
      view = { default = { layout = "diff2_horizontal" } },
    },
  },
}
