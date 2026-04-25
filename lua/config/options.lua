-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- CRITICAL: Disable ALL auto-formatting (must be before other options)
vim.g.autoformat = false  -- Override LazyVim's default of true

-- MATIKAN EditorConfig sepenuhnya
vim.g.editorconfig = false
vim.b.editorconfig = false
vim.g.editorconfig_enable = false

-- Fix ^M (carriage return) characters when pasting from external sources
vim.opt.fileformats = { "unix", "dos", "mac" }
vim.opt.fileformat = "unix"

-- Indentasi settings
vim.opt.tabstop = 4        -- Number of spaces that a <Tab> counts for
vim.opt.shiftwidth = 4     -- Number of spaces to use for each step of (auto)indent
vim.opt.softtabstop = 4    -- Number of spaces that a <Tab> uses while editing
vim.opt.expandtab = true   -- Use spaces instead of tabs
vim.opt.smartindent = true -- Smart autoindenting
vim.opt.autoindent = true  -- Copy indent from current line when starting new line

-- CRITICAL: Don't add EOF newline - prevent git changes!
-- Must be set globally AND in BufWritePre
vim.opt.fixendofline = false
vim.opt.endofline = false
vim.opt.binary = false

-- MATIKAN semua backup yang bisa modify file
vim.opt.backup = false
vim.opt.writebackup = false
vim.opt.autowrite = false
vim.opt.autowriteall = false

-- DON'T auto-remove ^M on file read - this causes file modification!
-- Use :CleanCarriageReturns command manually if needed
vim.api.nvim_create_user_command("CleanCarriageReturns", function()
  vim.cmd([[silent! %s/\r$//e]])
  print("Carriage returns cleaned!")
end, { desc = "Remove ^M characters from buffer" })

-- Override :w to use noautocmd write by default
vim.api.nvim_create_user_command("W", function()
  -- Ini akan melewati SEMUA autocmd BufWritePre
  local filepath = vim.fn.expand("%")
  vim.cmd("noautocmd write " .. filepath)
  print("✓ Preserved: " .. vim.fn.expand("%:t"))
end, { desc = "Write without any autocmds" })

-- Keymap untuk normal save yang aman
vim.keymap.set("n", "<leader>w", ":W<CR>", { desc = "Safe write (no autocmd)" })
vim.keymap.set("n", "<leader>ww", ":w<CR>", { desc = "Normal write (with autocmd)" })

-- Ctrl+S untuk save di semua mode (normal, insert, visual)
vim.keymap.set({ "n", "i", "v" }, "<C-s>", "<Esc>:w<CR>", { desc = "Save file" })

-- Disable ALL auto-formatting on save (must override LazyVim default)
vim.g.autoformat = false  -- Override LazyVim's default of true
vim.g.no_autoformat = true
vim.b.no_autoformat = true

-- Use system clipboard
vim.opt.clipboard = "unnamedplus"

-- Fix commentstring for blade files
vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
  pattern = { "*.blade.php", "*.blade" },
  callback = function()
    -- Set comment string for blade files: {{-- --}}
    vim.opt_local.commentstring = "{{-- %s --}}"
    vim.opt_local.comments = "b:{{--,b:--}}"
  end,
})

-- Simple debug - minimal output
vim.api.nvim_create_autocmd("BufWritePost", {
  callback = function()
    local filename = vim.fn.expand("%:t")

    -- Just show saved, no noise
    print("✓ " .. filename)
  end,
})

-- Command to check file details
vim.api.nvim_create_user_command("CheckFileDetails", function()
  local filepath = vim.fn.expand("%:p")
  local size = vim.fn.getfsize(filepath)
  local lines = vim.fn.line("$")
  local last_bytes = vim.fn.system("tail -c 20 " .. vim.fn.shellescape(filepath) .. " | od -c")

  print("File: " .. filepath)
  print("Size: " .. size .. " bytes")
  print("Lines: " .. lines)
  print("Last 20 bytes (hex dump):")
  print(last_bytes)
end, { desc = "Check file details for debugging" })

-- Add EOF newline to current file
vim.api.nvim_create_user_command("AddEOFNewline", function()
  local lines = vim.api.nvim_buf_get_lines(0, -2, -1, false)
  if #lines == 0 or lines[1] ~= "" then
    vim.api.nvim_buf_set_lines(0, -1, -1, false, { "" })
    print("✓ EOF newline added")
  else
    print("✓ EOF newline already exists")
  end
end, { desc = "Add newline at end of file" })

-- Custom write command that doesn't trigger BufWritePre/Post
vim.api.nvim_create_user_command("WritePreserve", function()
  -- Write without any autocmds or modifications
  vim.cmd("noautocmd write!")

  -- Refresh git index to update EOL/metadata
  local filepath = vim.fn.expand("%:p")
  local git_dir = vim.fn.finddir(".git", filepath .. ";")
  if git_dir ~= "" then
    vim.fn.system("git add --refresh " .. vim.fn.shellescape(filepath))
  end

  print("File preserved exactly as-is")
end, { desc = "Write file without modifications" })

-- Map :W to the safe write command
vim.api.nvim_create_user_command("W", function()
  vim.cmd("noautocmd write!")

  -- Refresh git index
  local filepath = vim.fn.expand("%:p")
  local git_dir = vim.fn.finddir(".git", filepath .. ";")
  if git_dir ~= "" then
    vim.fn.system("git add --refresh " .. vim.fn.shellescape(filepath))
  end
end, { desc = "Write without autocmds" })

-- VSCode-like keymaps for text selection
-- Ctrl+A to select all content in buffer
vim.keymap.set({ "n", "v", "i" }, "<C-a>", "<Esc>ggVG", { desc = "Select All" })

-- Additional VSCode-like enhancements
-- Ctrl+C to copy selection to system clipboard (in visual mode)
vim.keymap.set("v", "<C-c>", '"+y', { desc = "Copy to Clipboard" })

-- Ctrl+V to paste from system clipboard (in insert and normal mode)
vim.keymap.set("i", "<C-v>", '<Esc>"+pa', { desc = "Paste from Clipboard" })
vim.keymap.set("n", "<C-v>", '"+P', { desc = "Paste from Clipboard" })

-- Ctrl+X to cut selection to system clipboard (in visual mode)
vim.keymap.set("v", "<C-x>", '"+d', { desc = "Cut to Clipboard" })

-- Ctrl+Z to undo (in insert and normal mode)
vim.keymap.set("i", "<C-z>", "<Esc>u", { desc = "Undo" })
vim.keymap.set("n", "<C-z>", "u", { desc = "Undo" })

-- Ctrl+Y to redo (in insert and normal mode)
vim.keymap.set("i", "<C-y>", "<Esc><C-r>", { desc = "Redo" })
vim.keymap.set("n", "<C-y>", "<C-r>", { desc = "Redo" })

-- Note: Ctrl+D is handled by vim-visual-multi plugin for multi-cursor selection
-- Ctrl+D selects next occurrence of word under cursor (like VSCode)

-- Move selected lines up and down with Alt+PageUp/PageDown (like VSCode Alt+Up/Down)
-- In visual mode: Move the selected lines
-- In normal mode: Move current line
-- In insert mode: Move current line

-- Primary mappings with Alt key
vim.keymap.set("v", "<M-PageUp>", ":m '<-2<CR>gv=gv", { desc = "Move Selection Up" })
vim.keymap.set("v", "<M-PageDown>", ":m '>+1<CR>gv=gv", { desc = "Move Selection Down" })
vim.keymap.set("n", "<M-PageUp>", ":m .-2<CR>==", { desc = "Move Line Up" })
vim.keymap.set("n", "<M-PageDown>", ":m .+1<CR>==", { desc = "Move Line Down" })
vim.keymap.set("i", "<M-PageUp>", "<Esc>:m .-2<CR>==gi", { desc = "Move Line Up" })
vim.keymap.set("i", "<M-PageDown>", "<Esc>:m .+1<CR>==gi", { desc = "Move Line Down" })

-- Alternative mappings using Alt+Shift+Up/Down (more reliable in terminals)
vim.keymap.set("v", "<M-S-Up>", ":m '<-2<CR>gv=gv", { desc = "Move Selection Up" })
vim.keymap.set("v", "<M-S-Down>", ":m '>+1<CR>gv=gv", { desc = "Move Selection Down" })
vim.keymap.set("n", "<M-S-Up>", ":m .-2<CR>==", { desc = "Move Line Up" })
vim.keymap.set("n", "<M-S-Down>", ":m .+1<CR>==", { desc = "Move Line Down" })
vim.keymap.set("i", "<M-S-Up>", "<Esc>:m .-2<CR>==gi", { desc = "Move Line Up" })
vim.keymap.set("i", "<M-S-Down>", "<Esc>:m .+1<CR>==gi", { desc = "Move Line Down" })

-- Alternative mappings using Alt+k/j (vim-style)
vim.keymap.set("v", "<M-k>", ":m '<-2<CR>gv=gv", { desc = "Move Selection Up" })
vim.keymap.set("v", "<M-j>", ":m '>+1<CR>gv=gv", { desc = "Move Selection Down" })
vim.keymap.set("n", "<M-k>", ":m .-2<CR>==", { desc = "Move Line Up" })
vim.keymap.set("n", "<M-j>", ":m .+1<CR>==", { desc = "Move Line Down" })
vim.keymap.set("i", "<M-k>", "<Esc>:m .-2<CR>==gi", { desc = "Move Line Up" })
vim.keymap.set("i", "<M-j>", "<Esc>:m .+1<CR>==gi", { desc = "Move Line Down" })

-- Leader key alternatives (most reliable)
vim.keymap.set("v", "<leader>k", ":m '<-2<CR>gv=gv", { desc = "Move Selection Up" })
vim.keymap.set("v", "<leader>j", ":m '>+1<CR>gv=gv", { desc = "Move Selection Down" })
vim.keymap.set("n", "<leader>k", ":m .-2<CR>==", { desc = "Move Line Up" })
vim.keymap.set("n", "<leader>j", ":m .+1<CR>==", { desc = "Move Line Down" })
vim.keymap.set("i", "<leader>k", "<Esc>:m .-2<CR>==gi", { desc = "Move Line Up" })
vim.keymap.set("i", "<leader>j", "<Esc>:m .+1<CR>==gi", { desc = "Move Line Down" })

-- Move lines left/right (indent/dedent) with Alt+H/L
-- NOTE: Using Ctrl+Alt+H/L to avoid conflict with Ctrl+H/L (window navigation)
-- Ctrl+Alt+H = Move left (dedent/shift left)
-- Ctrl+Alt+L = Move right (indent/shift right)
vim.keymap.set("v", "<C-M-h>", "<gv", { desc = "Move Selection Left" })
vim.keymap.set("v", "<C-M-l>", ">gv", { desc = "Move Selection Right" })
vim.keymap.set("n", "<C-M-h>", "<<", { desc = "Move Line Left" })
vim.keymap.set("n", "<C-M-l>", ">>", { desc = "Move Line Right" })
vim.keymap.set("i", "<C-M-h>", "<C-o><<", { desc = "Move Line Left" })
vim.keymap.set("i", "<C-M-l>", "<C-o>>>", { desc = "Move Line Right" })

-- Comment/uncomment lines (like VSCode Ctrl+/)
-- Single line comment in normal mode
vim.keymap.set("n", "<C-/>", "gcc", { desc = "Toggle Comment", remap = true })
vim.keymap.set("n", "<C-_>", "gcc", { desc = "Toggle Comment", remap = true })

-- Single line comment in visual mode (comment selection)
vim.keymap.set("v", "<C-/>", "gc", { desc = "Toggle Comment", remap = true })
vim.keymap.set("v", "<C-_>", "gc", { desc = "Toggle Comment", remap = true })

-- Alternative: Alt+/ for commenting (if Ctrl+/ doesn't work in terminal)
vim.keymap.set("n", "<M-/>", "gcc", { desc = "Toggle Comment", remap = true })
vim.keymap.set("v", "<M-/>", "gc", { desc = "Toggle Comment", remap = true })
vim.keymap.set("i", "<M-/>", "<C-o>gcc", { desc = "Toggle Comment", remap = true })

-- Leader key alternatives for commenting
vim.keymap.set("n", "<leader>/", "gcc", { desc = "Toggle Comment", remap = true })
vim.keymap.set("v", "<leader>/", "gc", { desc = "Toggle Comment", remap = true })

-- Block comment (multiple lines) with Ctrl+Shift+/ (VSCode-style)
-- This creates /* */ style comments in languages that support it
vim.keymap.set("n", "<C-S-/>", "gcc", { desc = "Toggle Block Comment", remap = true })
vim.keymap.set("v", "<C-S-/>", "gc", { desc = "Toggle Block Comment", remap = true })

-- Alternative: Alt+Shift+/ for block comments
vim.keymap.set("n", "<M-S-/>", "gbc", { desc = "Toggle Block Comment", remap = true })
vim.keymap.set("v", "<M-S-/>", "gb", { desc = "Toggle Block Comment", remap = true })
vim.keymap.set("i", "<M-S-/>", "<C-o>gbc", { desc = "Toggle Block Comment", remap = true })
