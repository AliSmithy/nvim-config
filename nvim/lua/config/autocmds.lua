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

-- Sync the terminal cursor color via OSC 12:
--   - Insert/Replace (thin bar): bright Cursor color so it stays visible over dim indent guides
--   - Normal/Visual (solid block): softer Comment color so the full block isn't overly bright
local last_cursor_color = nil

local function send_osc(seq)
  if vim.api.nvim_ui_send then
    vim.api.nvim_ui_send(seq)
  end
end

local function sync_cursor_color(mode, force)
  mode = mode or vim.fn.mode(1)
  local color
  if mode:match("^[iR]") then
    color = vim.api.nvim_get_hl(0, { name = "Cursor", link = false }).bg
  else
    color = vim.api.nvim_get_hl(0, { name = "Comment", link = false }).fg
      or vim.api.nvim_get_hl(0, { name = "Cursor", link = false }).bg
  end
  if color and (force or color ~= last_cursor_color) then
    last_cursor_color = color
    send_osc(string.format("\027]12;#%06x\007", color))
  end
end

vim.api.nvim_create_autocmd({ "UIEnter", "ColorScheme", "VimResume" }, {
  desc = "Set terminal cursor color from colorscheme",
  callback = function() sync_cursor_color(nil, true) end,
})
vim.api.nvim_create_autocmd("ModeChanged", {
  desc = "Adjust terminal cursor brightness per mode",
  callback = function() sync_cursor_color(vim.v.event.new_mode, false) end,
})
vim.api.nvim_create_autocmd({ "VimLeavePre", "VimSuspend" }, {
  desc = "Reset terminal cursor color on exit",
  callback = function()
    last_cursor_color = nil
    send_osc("\027]112\007")
  end,
})
