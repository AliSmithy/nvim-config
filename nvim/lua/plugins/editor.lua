return {
  { "windwp/nvim-autopairs", event = "InsertEnter", opts = {} },
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {},
    keys = {
      { "]h", "<Cmd>Gitsigns nav_hunk next<CR>", desc = "Next change" },
      { "[h", "<Cmd>Gitsigns nav_hunk prev<CR>", desc = "Previous change" },
      { "<leader>gb", "<Cmd>Gitsigns blame_line<CR>", desc = "Blame line" },
      { "<leader>gp", "<Cmd>Gitsigns preview_hunk<CR>", desc = "Preview change" },
      { "<leader>gr", "<Cmd>Gitsigns reset_hunk<CR>", desc = "Undo change" },
    },
  },
  {
    "akinsho/toggleterm.nvim",
    version = "*",
    keys = { { [[<C-\>]], desc = "Toggle terminal" } },
    opts = { open_mapping = [[<C-\>]], direction = "horizontal", size = 15 },
  },
}
