return {
  "saghen/blink.cmp",
  version = "1.*",
  event = "InsertEnter",
  dependencies = { "rafamadriz/friendly-snippets" },
  opts = {
    -- Tab or Enter accepts a suggestion, like VS Code
    keymap = { preset = "super-tab", ["<CR>"] = { "accept", "fallback" } },
    appearance = { nerd_font_variant = "mono" },
    completion = {
      documentation = { auto_show = true, window = { border = "rounded" } },
      menu = { border = "rounded" },
    },
    signature = { enabled = true, window = { border = "rounded" } },
    sources = { default = { "lsp", "path", "snippets", "buffer" } },
    fuzzy = { implementation = "prefer_rust_with_warning" },
  },
}
