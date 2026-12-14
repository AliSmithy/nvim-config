vim.api.nvim_create_autocmd("TextYankPost", {
  desc = "Flash yanked text",
  callback = function() vim.hl.on_yank() end,
})

-- Pick up changes made outside Neovim (other editors, git, AI agents, ...):
-- reload unmodified buffers and refresh the file tree's git markers.
vim.opt.autoread = true

local function refresh_from_disk()
  if vim.fn.getcmdwintype() == "" and vim.fn.mode() ~= "c" then
    vim.cmd("silent! checktime")
  end
  local ok, api = pcall(require, "nvim-tree.api")
  if ok and api.tree.is_visible() then
    api.tree.reload()
  end
end

vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "TermLeave" }, {
  desc = "Refresh files and tree from disk",
  callback = refresh_from_disk,
})

-- Also poll every 2 seconds, so changes show up while Neovim stays focused.
local timer = (vim.uv or vim.loop).new_timer()
timer:start(2000, 2000, vim.schedule_wrap(refresh_from_disk))

vim.api.nvim_create_autocmd("FileChangedShellPost", {
  desc = "Tell me when a file was reloaded",
  callback = function(args)
    vim.notify("Reloaded from disk: " .. vim.fn.fnamemodify(args.file, ":~:."), vim.log.levels.INFO)
  end,
})
