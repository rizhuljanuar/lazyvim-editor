# Quick Reference - Git Whitespace Issues

## The Problem
After saving files without changes, Git detects modifications.

## Root Cause
1. **LazyVim default:** `vim.g.autoformat = true`
2. **Your config:** `vim.g.no_autoformat = true` (doesn't override!)
3. **Result:** Formatters add EOF newlines → Git changes

## The Fix ✅
```lua
vim.g.autoformat = false  -- Overrides LazyVim default
vim.opt.endofline = false  -- Don't add EOF newlines
```

## Your Debug Commands
```vim
:ShowFormatters      -- Check active formatters
:DebugFile          -- Detailed file analysis
:GDiffWhitespace    -- Show git diff
:DebugSave          -- Track modifications on save
```

## Your Safe Write Command
```vim
:W  " Write without autocmds
```

## Add EOF Newline Manually
```vim
:AddEOFNewline
```

## Test Your Setup
```bash
cd /root/TaskKantor/cbs-web
nvim routes/transaksi-pemindahan-bukuan.php
# Press :w then :q
git status  # Should show: nothing to commit
```

## Verification
```vim
:lua print(vim.g.autoformat)  -- Should print: false
:lua print(vim.bo.endofline)  -- Should print: false
```

## Files Modified
- `/root/.config/nvim/lua/config/options.lua` - Main fix
- `/root/.config/nvim/lua/plugins/php.lua` - Conform syntax
- `/root/.config/nvim/lua/plugins/debug.lua` - Debug tools

## Status: ✅ FIXED
All configurations updated. Restart Neovim and test!
