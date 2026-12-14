-- Scrollbar on the right (like VS Code's minimap markers):
-- shows git changes, errors/warnings, search matches and the cursor position.
return {
  "lewis6991/satellite.nvim",
  event = { "BufReadPost", "BufNewFile" },
  opts = {
    excluded_filetypes = { "NvimTree", "lazy", "mason", "TelescopePrompt" },
  },
}
