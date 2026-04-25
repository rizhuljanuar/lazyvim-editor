-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Remove default Ctrl+L mapping (redraw/clear search) before overriding
vim.keymap.del("n", "<C-l>")

-- Window navigation keymaps (Ctrl+H/J/K/L)
-- Using expr to handle terminal keybinding issues
vim.keymap.set("n", "<C-h>", function()
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<C-w>h", true, true, true), "n", true)
end, { desc = "Go to left window", silent = true })

vim.keymap.set("n", "<C-l>", function()
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<C-w>l", true, true, true), "n", true)
end, { desc = "Go to right window", silent = true })

vim.keymap.set("n", "<C-j>", function()
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<C-w>j", true, true, true), "n", true)
end, { desc = "Go to lower window", silent = true })

vim.keymap.set("n", "<C-k>", function()
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<C-w>k", true, true, true), "n", true)
end, { desc = "Go to upper window", silent = true })

-- Clipboard keymaps for copy/paste with system clipboard
-- Copy to system clipboard (visual mode)
vim.keymap.set("v", "<C-c>", '"+y', { desc = "Copy to system clipboard", noremap = true, silent = true })
-- Paste from system clipboard (insert mode)
vim.keymap.set("i", "<C-v>", '<Esc>"+pa', { desc = "Paste from system clipboard", noremap = true, silent = true })
-- Paste from system clipboard (normal mode)
vim.keymap.set("n", "<C-v>", '"+P', { desc = "Paste from system clipboard", noremap = true, silent = true })
-- Cut to system clipboard (visual mode)
vim.keymap.set("v", "<C-x>", '"+d', { desc = "Cut to system clipboard", noremap = true, silent = true })

-- Move selection up and down with Alt+PageUp/PageDown
-- vim.keymap.set("v", "<A-k", ":m '<-2<CR>gv=gv", { desc = "Move selection up", noremap = true, silent = true })
-- vim.keymap.set("v", "<A-j>", ":m '>+1<CR>gv=gv", { desc = "Move selection down", noremap = true, silent = true })

-- Move selection left and right with Alt+Home/End (indent/dedent)
-- vim.keymap.set("v", "<A-h>", "<gv", { desc = "Move selection left", remap = true })
-- vim.keymap.set("v", "<A-l>", ">gv", { desc = "Move selection right", remap = true })
