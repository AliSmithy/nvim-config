-- VS Code style arrows in the tree:
--   Right: expand a closed folder, step into an open one, preview a file
--   Left:  collapse an open folder, otherwise jump to the parent folder,
--          but never above the project folder nvim was opened in
local function on_attach(bufnr)
  local api = require("nvim-tree.api")
  api.config.mappings.default_on_attach(bufnr)

  local function map(key, fn, desc)
    vim.keymap.set("n", key, fn, { buffer = bufnr, nowait = true, silent = true, desc = desc })
  end

  local function right()
    local node = api.tree.get_node_under_cursor()
    if not node then return end
    if node.type == "directory" then
      if node.open then
        vim.cmd("normal! j")
      else
        api.node.open.edit()
      end
    else
      api.node.open.preview()
    end
  end

  local function left()
    local node = api.tree.get_node_under_cursor()
    if not node then return end
    -- The top line is the project folder itself (nvim-tree calls it ".."). Opening
    -- it would move the tree up to the parent folder, so stop here instead.
    if node.name == ".." or node.parent == nil then return end
    if node.type == "directory" and node.open then
      api.node.open.edit() -- collapses it
    else
      api.node.navigate.parent()
    end
  end

  map("<Right>", right, "Expand / open")
  map("l", right, "Expand / open")
  map("<Left>", left, "Collapse / go to parent")
  map("h", left, "Collapse / go to parent")
end

return {
  "nvim-tree/nvim-tree.lua",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  cmd = { "NvimTreeToggle", "NvimTreeFindFile" },
  keys = {
    { "<C-b>", "<Cmd>NvimTreeToggle<CR>", desc = "Toggle file explorer" },
    { "<leader>e", "<Cmd>NvimTreeFindFile<CR>", desc = "Show current file in explorer" },
  },
  opts = {
    on_attach = on_attach,
    view = { width = 32 },
    renderer = { group_empty = true },
    git = { ignore = false },
    update_focused_file = { enable = true },
  },
}
