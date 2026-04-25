# Neovim + Git Whitespace Debugging Guide

## ✅ GOOD NEWS: Your Formatters Are DISABLED!

Running `:ConformInfo` shows:
- `pint` and `php_cs_fixer` are **unavailable** (commands not found)
- `format_on_save = false` is working correctly
- **Formatters are NOT the cause of your Git changes**

## 🔍 Step-by-Step Debugging

### Step 1: See What Git is Detecting

Run these commands to see hidden/whitespace changes:

```bash
# Show whitespace differences with special characters highlighted
git diff --ws-error-highlight=all

# Show ONLY whitespace changes (ignore code changes)
git diff -w

# Character-level diff (shows exact changes)
git diff --word-diff=color

# Check for CRLF/LF issues
git diff | grep -I $'^.*\r'
```

### Step 2: Check Which Formatter is Attached

```vim
:ConformInfo
```

This shows:
- Active formatters for current buffer
- Format-on-save status
- Available formatters

**Alternative:**
```vim
:lua print(vim.inspect(vim.lsp.get_active_clients()))
```

### Step 3: Temporarily Disable Format-on-Save

```vim
" Check current settings
:lua print(vim.g.autoformat or "nil")
:lua print(vim.g.no_autoformat or "nil")

" Disable for current buffer
:lua vim.b.autoformat = false

" LazyVim built-in command (if available)
:FormatDisable
```

### Step 4: Use Your Debug Tools

I've created these commands for you:

```vim
" Load debug tools
:source /root/.config/nvim/debug_whitespace.lua

" Show detailed file analysis
:DebugFile

" Track modifications during save
:DebugSave
```

## 🛠️ Your Current Configuration

You have excellent protections already in place:

```lua
-- ✅ Prevents EOF newline modification
vim.opt.fixendofline = false
vim.opt.endofline = false

-- ✅ Disables auto-formatting
vim.g.no_autoformat = true
vim.b.no_autoformat = true

-- ✅ PHP formatters disabled
opts.format_on_save = false

-- ✅ Safe write command
:W  " Write without autocmds
```

## 🧪 Test Your Setup

```bash
# I've created a test file for you:
cd /root/.config/nvim
nvim test_git_file.txt
# Press :w then :q

# Check if git detected changes:
git diff test_git_file.txt
```

## 🎯 Most Likely Culprits

Since formatters are disabled, the issue is likely:

1. **EOF Newline Missing/Extra**
   - Files without trailing newline
   - Check with: `od -c filename | tail -2`

2. **CRLF vs LF Line Endings**
   - Windows-style (`\r\n`) vs Unix (`\n`)
   - Check with: `file filename` or `od -c filename | grep '\\r'`

3. **Trailing Whitespace**
   - Spaces/tabs at end of lines
   - Check with: `cat -A filename`

4. **LSP Formatting**
   - Some LSPs format on save independently
   - Check with: `:lua print(vim.inspect(vim.lsp.get_active_clients()))`

## 🔧 Recommended Fixes

### Fix 1: Enforce Consistent Line Endings

Add to `~/.gitconfig`:
```bash
git config --global core.autocrlf input
```

Create `.gitattributes` in your project:
```
* text eol=lf
*.php text eol=lf
*.js text eol=lf
*.css text eol=lf
```

### Fix 2: Disable LSP Formatting

Your `lua/plugins/php.lua` already does this:
```lua
on_attach = function(client, bufnr)
  client.server_capabilities.documentFormattingProvider = false
  client.server_capabilities.documentRangeFormattingProvider = false
end
```

### Fix 3: Use Your Safe Write Command

```vim
" Instead of :w, use:
:W
```

This bypasses all autocmds and writes the file exactly as-is.

## 📊 Diagnostic Checklist

- [ ] Run `:ConformInfo` - verify formatters are disabled
- [ ] Run `git diff --ws-error-highlight=all` - see what changed
- [ ] Run `:DebugFile` - check buffer settings
- [ ] Test with `:W` instead of `:w`
- [ ] Check file with `od -c filename` - see hidden characters
- [ ] Verify LSP formatting is disabled

## 🎉 Expected Result

If everything is configured correctly:
```bash
$ git status
nothing to commit, working tree clean
```

After opening and saving a file without changes:
```bash
$ nvim file.php
# Press :w then :q
$ git status
nothing to commit, working tree clean
```

## 📝 Next Steps

1. Test with the provided `test_git_file.txt`
2. Run `:DebugFile` on a problematic file
3. Share the output of `git diff --ws-error-highlight=all` if issues persist
