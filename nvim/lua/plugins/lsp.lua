-- Language servers are installed by Mason. Add more names to ensure_installed,
-- or run :Mason to browse and install interactively.
return {
  { "mason-org/mason.nvim", lazy = false, opts = { ui = { border = "rounded" } } },
  {
    "mason-org/mason-lspconfig.nvim",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = { "mason-org/mason.nvim", "neovim/nvim-lspconfig" },
    opts = {
      ensure_installed = { "lua_ls", "pyright", "ts_ls", "bashls", "jsonls", "html", "cssls" },
    },
    config = function(_, opts)
      vim.lsp.config("lua_ls", {
        settings = { Lua = { diagnostics = { globals = { "vim" } } } },
      })
      require("mason-lspconfig").setup(opts)

      vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(ev)
          local function map(keys, fn, desc)
            vim.keymap.set("n", keys, fn, { buffer = ev.buf, desc = desc })
          end
          local tb = function(name) return function() require("telescope.builtin")[name]() end end
          map("gd", tb("lsp_definitions"), "Go to definition")
          map("<F12>", tb("lsp_definitions"), "Go to definition")
          map("gr", tb("lsp_references"), "References")
          map("<S-F12>", tb("lsp_references"), "References")
          map("<F2>", vim.lsp.buf.rename, "Rename symbol")
          map("<leader>cr", vim.lsp.buf.rename, "Rename symbol")
          map("<leader>ca", vim.lsp.buf.code_action, "Code action")
          map("<C-.>", vim.lsp.buf.code_action, "Code action")
          map("<leader>cd", vim.diagnostic.open_float, "Line diagnostics")
          map("K", function() vim.lsp.buf.hover({ border = "rounded" }) end, "Hover docs")
        end,
      })
    end,
  },
  {
    "stevearc/conform.nvim",
    cmd = "ConformInfo",
    keys = {
      { "<leader>cf", function() require("conform").format({ lsp_format = "fallback" }) end, desc = "Format file" },
      { "<A-S-f>", function() require("conform").format({ lsp_format = "fallback" }) end, desc = "Format file" },
    },
    opts = {},
  },
}
