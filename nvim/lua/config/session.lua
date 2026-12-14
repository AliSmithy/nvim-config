-- Per-project sessions: running `nvim` with no file arguments in a folder restores the
-- files, splits and file tree you had open there last time.
-- Sessions live in ~/.local/state/nvim/sessions/, one file per working directory.
-- Saved on every buffer switch/write and on exit, so closing the terminal window also keeps it.

local dir = vim.fn.stdpath("state") .. "/sessions/"
vim.fn.mkdir(dir, "p")
vim.opt.sessionoptions = { "buffers", "curdir", "folds", "tabpages", "winsize", "globals" }

local restoring = false

local function session_file()
  return dir .. vim.fn.getcwd():gsub("[/\\:]", "%%") .. ".vim"
end

local function has_real_files()
  for _, b in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[b].buflisted and vim.bo[b].buftype == "" and vim.api.nvim_buf_get_name(b) ~= "" then
      return true
    end
  end
  return false
end

local function save()
  if restoring or vim.g.session_disabled or not has_real_files() then return end
  local ok, api = pcall(require, "nvim-tree.api")
  vim.g.Tree_open = (ok and api.tree.is_visible()) and 1 or 0
  pcall(vim.cmd, "silent! mksession! " .. vim.fn.fnameescape(session_file()))
end

local function restore()
  local file = session_file()
  if vim.fn.filereadable(file) == 0 then return end
  restoring = true
  pcall(vim.cmd, "silent! source " .. vim.fn.fnameescape(file))
  -- the tree's window comes back as an empty placeholder; remove it and reopen the real tree
  for _, w in ipairs(vim.api.nvim_list_wins()) do
    local b = vim.api.nvim_win_get_buf(w)
    if vim.api.nvim_buf_get_name(b):match("NvimTree_%d+$") and #vim.api.nvim_list_wins() > 1 then
      pcall(vim.api.nvim_win_close, w, true)
    end
  end
  for _, b in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_get_name(b):match("NvimTree_%d+$") then
      pcall(vim.api.nvim_buf_delete, b, { force = true })
    end
  end
  if vim.g.Tree_open == 1 then
    local ok, api = pcall(require, "nvim-tree.api")
    if ok then api.tree.open({ focus = false }) end
  end
  restoring = false
end

vim.api.nvim_create_autocmd("VimEnter", {
  nested = true,
  callback = function()
    if vim.fn.argc() == 0 and not vim.g.started_with_stdin then
      vim.schedule(restore)
    end
  end,
})
vim.api.nvim_create_autocmd("StdinReadPre", { callback = function() vim.g.started_with_stdin = true end })
vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "VimLeavePre", "FocusLost" }, {
  callback = function() save() end,
})

vim.api.nvim_create_user_command("SessionDelete", function()
  os.remove(session_file())
  vim.g.session_disabled = true
  vim.notify("Session for this folder deleted (not saving until restart)")
end, { desc = "Forget the saved session for this folder" })
