local o = vim.opt

o.number = true
o.relativenumber = false -- set true for numbers relative to the cursor
o.mouse = "a"
o.clipboard = "unnamedplus" -- share clipboard with the system (needs xclip)
o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2
o.smartindent = true
o.wrap = false
o.ignorecase = true
o.smartcase = true
o.termguicolors = true
o.signcolumn = "yes"
o.cursorline = true
o.scrolloff = 8
o.splitright = true
o.splitbelow = true
o.undofile = true
o.updatetime = 250
o.timeoutlen = 400
o.showmode = false
o.confirm = true
o.laststatus = 3
o.fillchars = { eob = " " }
o.arabicshape = false -- let the terminal join Persian/Arabic letters (nvim shaping breaks Persian)

-- nvim-tree replaces netrw
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

vim.diagnostic.config({
  virtual_text = true,
  severity_sort = true,
  float = { border = "rounded" },
})
