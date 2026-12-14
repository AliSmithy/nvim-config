return {
  "catppuccin/nvim",
  name = "catppuccin",
  lazy = false,
  priority = 1000,
  opts = {
    flavour = "mocha", -- latte, frappe, macchiato, mocha
    integrations = {
      nvimtree = true,
      telescope = { enabled = true },
      gitsigns = true,
      which_key = true,
      mason = true,
      blink_cmp = true,
      treesitter = true,
      indent_blankline = { enabled = true, scope_color = "surface2" },
      native_lsp = { enabled = true },
    },
  },
  config = function(_, opts)
    require("catppuccin").setup(opts)
    vim.cmd.colorscheme("catppuccin")
  end,
}
