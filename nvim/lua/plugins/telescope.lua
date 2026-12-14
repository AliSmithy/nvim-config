return {
  "nvim-telescope/telescope.nvim",
  cmd = "Telescope",
  dependencies = {
    "nvim-lua/plenary.nvim",
    { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
  },
  keys = {
    { "<C-p>", "<Cmd>Telescope find_files<CR>", desc = "Find files" },
    { "<leader><space>", "<Cmd>Telescope find_files<CR>", desc = "Find files" },
    { "<leader>ff", "<Cmd>Telescope find_files hidden=true<CR>", desc = "Find files (incl. hidden)" },
    { "<leader>fg", "<Cmd>Telescope live_grep<CR>", desc = "Search text in project" },
    { "<leader>fb", "<Cmd>Telescope buffers<CR>", desc = "Open tabs" },
    { "<leader>fr", "<Cmd>Telescope oldfiles<CR>", desc = "Recent files" },
    { "<leader>fh", "<Cmd>Telescope help_tags<CR>", desc = "Help" },
    { "<leader>fk", "<Cmd>Telescope keymaps<CR>", desc = "Keymaps" },
    { "<leader>fd", "<Cmd>Telescope diagnostics<CR>", desc = "Problems" },
  },
  config = function()
    local telescope = require("telescope")
    telescope.setup({
      defaults = {
        file_ignore_patterns = { "%.git/", "node_modules/" },
        layout_config = { prompt_position = "top" },
        sorting_strategy = "ascending",
      },
    })
    pcall(telescope.load_extension, "fzf")
  end,
}
