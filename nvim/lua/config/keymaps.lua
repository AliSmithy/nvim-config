local map = vim.keymap.set

-- VS Code style
map({ "n", "i", "v" }, "<C-s>", "<Cmd>w<CR><Esc>", { desc = "Save file" })
map("n", "<C-/>", "gcc", { remap = true, desc = "Toggle comment" })
map("v", "<C-/>", "gc", { remap = true, desc = "Toggle comment" })
map("n", "<C-_>", "gcc", { remap = true, desc = "Toggle comment" }) -- some terminals send C-_ for C-/
map("v", "<C-_>", "gc", { remap = true, desc = "Toggle comment" })
map("n", "<A-j>", "<Cmd>m .+1<CR>==", { desc = "Move line down" })
map("n", "<A-k>", "<Cmd>m .-2<CR>==", { desc = "Move line up" })
map("v", "<A-j>", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
map("v", "<A-k>", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })

-- General
map("n", "<Esc>", "<Cmd>nohlsearch<CR>")
map("n", "<leader>w", "<Cmd>w<CR>", { desc = "Save" })
map("n", "<leader>q", "<Cmd>qa<CR>", { desc = "Quit Neovim" })
map("v", "<", "<gv")
map("v", ">", ">gv")

-- Windows
map("n", "<C-h>", "<C-w>h", { desc = "Window left" })
map("n", "<C-j>", "<C-w>j", { desc = "Window down" })
map("n", "<C-k>", "<C-w>k", { desc = "Window up" })
map("n", "<C-l>", "<C-w>l", { desc = "Window right" })

-- Buffers (tabs at the top)
map("n", "<S-l>", "<Cmd>bnext<CR>", { desc = "Next tab" })
map("n", "<S-h>", "<Cmd>bprevious<CR>", { desc = "Previous tab" })
map("n", "<leader>x", "<Cmd>bp|bd #<CR>", { desc = "Close tab" })

-- Search in current file (VS Code Ctrl+F). Type, press Enter, then n / N for next / previous.
map("n", "<C-f>", "/", { desc = "Find in file" })
map("i", "<C-f>", "<Esc>/", { desc = "Find in file" })
