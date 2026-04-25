# Laravel Artisan Error Troubleshooting

## 🔴 Error: "Failed to get artisan commands"

```
Failed to get artisan commands. Make sure artisan is available.
```

---

## 🎯 Quick Fix (Most Common Issue)

### **You're Not in Laravel Project Root!**

This is the #1 cause of this error. The plugin needs to be in the Laravel project directory where the `artisan` file exists.

#### Check Current Directory:

```bash
# In Neovim terminal
:pwd

# Or in system terminal
pwd
```

#### Verify Artisan File Exists:

```bash
ls artisan
```

If you see `No such file or directory`, you're in the wrong directory!

#### Navigate to Laravel Project Root:

```bash
cd /path/to/your/laravel/project
nvim .
```

**Example:**
```bash
# Wrong ❌
cd ~/projects/laravel/app/Http/Controllers
nvim UserController.php

# Correct ✅
cd ~/projects/laravel
nvim app/Http/Controllers/UserController.php
```

---

## 🔍 Verify Laravel Project Detection

### Step 1: Check Plugin Status

In Neovim, run:
```vim
:LaravelStatus
```

### Expected Output:
```
✅ Laravel project detected
📁 Project: /path/to/laravel
🔧 Artisan: /path/to/laravel/artisan
```

### If NOT Detected:
```
❌ Laravel project not detected
```

Then you need to navigate to the correct directory.

---

## 🛠️ Solutions

### Solution 1: Open Neovim from Project Root

**Best Practice - Always open Neovim from Laravel project root:**

```bash
cd /path/to/laravel
nvim .
```

Then navigate to files using Telescope or file explorer:
```vim
:Telescope find_files
```

### Solution 2: Use Auto-Ch Directory (Optional)

Add this to your Neovim config to auto-change to project root:

```lua
-- In lua/plugins/laravel.lua or your init.lua
vim.api.nvim_create_autocmd("BufEnter", {
  callback = function()
    -- Find artisan file in parent directories
    local artisan_path = vim.fn.findfile("artisan", vim.fn.expand("%:p:h") .. ";")

    if artisan_path ~= "" then
      local project_root = vim.fn.fnamemodify(artisan_path, ":h")
      vim.cmd("lcd " .. project_root)
      print("✅ Laravel project detected: " .. project_root)
    end
  end,
})
```

### Solution 3: Manual Artisan Path Configuration

The plugin now includes auto-detection:
```lua
artisan = {
  path = vim.fn.findfile("artisan", vim.fn.getcwd() .. ";"),
},
```

This automatically searches for `artisan` file.

### Solution 4: Use Laravel Navigation Without Artisan

Even if artisan commands don't work, Laravel navigation still works:

```vim
:LaravelGoto          -- Smart navigation
:LaravelGoto view     -- Go to view
:LaravelGoto route    -- Go to route
:LaravelGoto controller -- Go to controller
```

Keybindings:
- `<leader>lg` - Laravel Go to Definition
- `<leader>lv` - Go to View
- `<leader>lrc` - Go to Route/Controller

---

## 📋 Verification Checklist

Before reporting an issue, check:

- [ ] You're in Laravel project root (where `artisan` exists)
- [ ] `artisan` file exists and is executable
- [ ] Run `:LaravelStatus` to verify detection
- [ ] Try `:LaravelGoto` command (doesn't need artisan)
- [ ] Check debug mode is enabled in config

---

## 🐛 Advanced Troubleshooting

### Check Plugin is Loaded

```vim
:Lazy load laravel.nvim
```

Should show plugin is loaded.

### Enable Debug Mode

Already enabled in config:
```lua
require("laravel").setup({
  debug = true,  -- Shows debug messages
  ...
})
```

### Manual Artisan Test

Test if artisan works directly:
```bash
php artisan --version
```

Expected output:
```
Laravel Framework 10.x.x (or 11.x.x)
```

If this fails, the issue is with your Laravel installation, not the plugin.

---

## 📁 Correct Project Structure

Your Laravel project should look like:

```
/laravel-project/
├── artisan          ← Must be here!
├── app/
├── bootstrap/
├── config/
├── database/
├── public/
├── resources/
│   └── views/
├── routes/
│   ├── api.php
│   └── web.php
├── composer.json
└── .env
```

**The plugin looks for `artisan` file in the root!**

---

## 🎯 Common Mistakes

### ❌ Wrong: Opening from Subdirectory
```bash
cd ~/projects/laravel/app/Http/Controllers
nvim UserController.php
```
**Problem:** Plugin can't find `artisan` from here

### ✅ Correct: Opening from Project Root
```bash
cd ~/projects/laravel
nvim .
```
**Solution:** Then navigate to files using file explorer or Telescope

---

## 🔧 Alternative: Use Telescope for File Navigation

If artisan commands don't work, use Telescope:

```vim
:Telescope find_files
```

Or set keybinding:
```vim
:nnoremap <leader>ff :Telescope find_files<CR>
```

---

## 📚 Summary

**Main Cause:** Not in Laravel project root
**Quick Fix:** `cd /path/to/laravel && nvim .`
**Verification:** Run `:LaravelStatus`
**Alternative:** Use `<leader>lg` for navigation (doesn't need artisan)

---

## ✅ Still Having Issues?

1. Check you're in the correct directory
2. Verify `artisan` file exists: `ls artisan`
3. Run `:LaravelStatus` to check detection
4. Try manual navigation: `:LaravelGoto`
5. Check debug messages (enabled by default)

**Remember:** Laravel navigation works even without artisan! Use `<leader>lg` for goto definition.
