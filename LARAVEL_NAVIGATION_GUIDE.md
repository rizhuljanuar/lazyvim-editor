# Laravel Navigation Guide for Neovim - TROUBLESHOOTING

## ✅ NEW: Blade Include Navigation & Autocomplete

**Added support for Blade `@include`, `@extends`, and components!**

### Blade Include Navigation:

#### Navigate with `gf`:
```blade
<!-- Place cursor on 'header' and press gf -->
@include('header')
<!-- → Opens resources/views/header.blade.php -->

<!-- Place cursor on 'layouts.app' and press gf -->
@extends('layouts.app')
<!-- → Opens resources/views/layouts/app.blade.php -->

<!-- Place cursor on 'components.button' and press gf -->
<x-components.button />
<!-- → Opens resources/views/components/button.blade.php -->
```

#### Navigate with Command:
```vim
:LaliGoto
```

### Blade Include Autocomplete:

When typing `@include(` or `@extends(`, you'll get autocomplete suggestions:

```blade
@in|  <!-- Shows list of all blade files -->
@include('header')
@include('footer')
@include('partials.sidebar')
@extends('layouts.app')
```

### Supported Patterns:

- `@include('filename')` - Navigate to included blade file
- `@extends('filename')` - Navigate to parent layout
- `@livewire('component')` - Navigate to Livewire component
- `<x-component />` - Navigate to Blade components
- `@component('component')` - Navigate to component files

---

## ⚠️ Current Issue: `gd` only works for packages/helpers, NOT for Laravel functions

### Problem:
- `gd` works for: `use App\Models\User;` → Goes to User model ✅
- `gd` DOESN'T work for: `view('dashboard')`, `route('users')` → "No locations found" ❌

### Why This Happens:

The Laravel.nvim plugin should **automatically** override `gd` when you're in a Laravel project, but it requires:

1. **Laravel project detection** (must be in project root with `artisan` file)
2. **PHP Treesitter parser** installed and working
3. **Plugin loaded** in PHP/Blade files

---

## 🔧 SOLUTION: Step-by-Step Troubleshooting

### Step 1: Verify Laravel Project Detection

Open your Laravel project in Neovim and check:

```vim
:LaravelStatus
```

**Expected output:**
- Should show "Laravel project detected"
- Should show project path
- Should show plugin is active

**If NOT detected:**
- Make sure you're in the Laravel project root (where `artisan` file exists)
- Check if `artisan` file exists: `ls artisan`

### Step 2: Install PHP Treesitter Parser

This is CRITICAL - Laravel.nvim needs Treesitter to parse PHP code:

```vim
:TSInstall php
```

Verify installation:
```vim
:TSInstallInfo php
```

Should show PHP parser is installed and active.

### Step 3: Test Manual Command First

Before using `gd`, test if the command works manually:

1. Open a PHP file in your Laravel project
2. Find a line like: `return view('dashboard');`
3. Place cursor anywhere on the line
4. Run command: `:LaravelGoto`

**If this works:**
- Plugin is working
- Problem is with the `gd` keybinding

**If this doesn't work:**
- Plugin is not detecting Laravel project
- Check Step 1 again

### Step 4: Test `gd` Keybinding

After manual command works, try `gd`:

1. Place cursor on `view('dashboard')` or `route('users')`
2. Press `gd`

**Expected behavior:**
- Should navigate to the view file or route definition
- Should NOT show "No locations found"

---

## 🎯 ALTERNATIVE: Use Manual Keybindings

If `gd` still doesn't work for Laravel functions, use these manual keybindings:

### Laravel-Specific Keybindings:

- **`<leader>lg`** - Laravel Smart Go to Definition
  ```php
  // Place cursor anywhere and press <leader>lg
  return view('dashboard');
  // → Goes to resources/views/dashboard.blade.php
  ```

- **`<leader>lv`** - Go to View specifically
  ```php
  return view('users.index');
  // Press <leader>lv to go to view
  ```

- **`<leader>lrc`** - Go to Route/Controller
  ```php
  Route::get('/users', UserController::class);
  // Press <leader>lrc to go to route/controller
  ```

### Manual Commands:

```vim
:LaravelGoto              " Smart auto-detection
:LaravelGoto view         " Go to view
:LaravelGoto route        " Go to route
:LaravelGoto controller   " Go to controller
```

---

## 📝 What Laravel.nvim CAN Navigate To:

### Views:
```php
view('dashboard')           → resources/views/dashboard.blade.php
view('users.index')         → resources/views/users/index.blade.php
view('auth.login')          → resources/views/auth/login.blade.php
```

### Routes:
```php
route('dashboard')          → routes/web.php (highlights route)
route('users.index')        → routes/web.php
```

### Controllers:
```php
UserController::class       → app/Http/Controllers/UserController.php
Route::get('/users', UserController::class)
```

### Config:
```php
config('app.name')          → config/app.php
config('database.default')  → config/database.php
```

### Translations:
```php
__('auth.failed')           → lang/en/auth.php
trans('messages.welcome')   → lang/en/messages.php
```

### Environment:
```php
env('APP_NAME')             → .env file
env('DB_CONNECTION')        → .env file
```

---

## 🚀 Common Issues & Solutions:

### Issue: "Failed to get artisan commands"

**Error Message:**
```
Failed to get artisan commands. Make sure artisan is available.
```

**Cause:**
- Laravel.nvim cannot find the `artisan` file
- You're not in a Laravel project directory
- The plugin hasn't detected the Laravel project root

**Solution 1: Verify You're in Laravel Project**

1. Check if `artisan` file exists in current directory:
   ```bash
   ls artisan
   ```

2. If not found, navigate to Laravel project root:
   ```bash
   cd /path/to/your/laravel/project
   nvim .
   ```

**Solution 2: Check Laravel Project Detection**

Run this command in Neovim:
```vim
:LaravelStatus
```

Expected output should show:
- Laravel project detected: ✅
- Project path: /path/to/project
- Artisan path: /path/to/project/artisan

**Solution 3: Manually Set Artisan Path**

If auto-detection fails, the plugin will try to find `artisan` automatically. The configuration now includes:
```lua
artisan = {
  path = vim.fn.findfile("artisan", vim.fn.getcwd() .. ";"),
},
```

**Solution 4: Use Alternative Commands**

If artisan commands don't work, you can still use Laravel navigation:
```vim
:LaravelGoto          -- Navigate with patterns
:LaravelGoto view     -- Go to view
:LaravelGoto route    -- Go to route
```

---

1. ✅ Open Laravel project in Neovim
2. ✅ Run `:LaravelStatus` to verify detection
3. ✅ Install PHP parser: `:TSInstall php`
4. ✅ Test manual command: `:LaravelGoto`
5. ✅ If manual works, use `<leader>lg` instead of `gd`
6. ✅ Or use specific commands: `<leader>lv`, `<leader>lrc`

---

## 💡 Why Use Manual Keybindings Instead of `gd`?

**Manual keybindings are MORE reliable because:**
1. They explicitly call Laravel navigation
2. No conflict with LSP `gd` mapping
3. Clear intent (view vs route vs controller)
4. Work even if auto-detection fails

**Recommended workflow:**
- Use `gd` for PHP classes, methods, and standard LSP navigation
- Use `<leader>lg` for Laravel functions (view, route, config, etc.)
- Use specific commands: `<leader>lv`, `<leader>lrc` for targeted navigation

---

## 📚 Additional Resources:

- Laravel.nvim GitHub: https://github.com/adibhanna/laravel.nvim
- Plugin documentation: Check `:help laravel` (if available)
- Report issues: https://github.com/adibhanna/laravel.nvim/issues

---

## ✅ Summary:

**Current Status:**
- `gd` works for PHP classes/packages (LSP) ✅
- `gd` doesn't work for Laravel functions ❌
- `<leader>lg` works for Laravel functions ✅
- Manual commands work ✅

**Recommendation:**
Use `<leader>lg` for Laravel navigation instead of relying on `gd` override. It's more explicit and reliable!

### Keybindings for Laravel Navigation:

1. **`<leader>lg`** - Laravel Smart Go to Definition
   - Use this on any Laravel function (view, route, config, etc.)
   - Example: Place cursor on `view('dashboard')` and press `<leader>lg`

2. **`<leader>lv`** - Go to View
   - Navigates to Blade view files
   - Example: `return view('users.index')` → `resources/views/users/index.blade.php`

3. **`<leader>lrc`** - Go to Route/Controller
   - Navigates to route definitions or controllers
   - Example: `Route::get('/users', ...)` → `routes/web.php`

### Manual Commands:

You can also use these commands directly:

- `:LaravelGoto` - Smart navigation (auto-detects type)
- `:LaravelGoto view` - Go to view
- `:LaravelGoto route` - Go to route
- `:LaravelGoto controller` - Go to controller

### Usage Examples:

#### 1. Navigate to View:
```php
// In your controller, place cursor on 'dashboard' and press <leader>lg
return view('dashboard');
// → Opens resources/views/dashboard.blade.php

// Or use the view-specific mapping
return view('users.profile');
// Place cursor anywhere and press <leader>lv
```

#### 2. Navigate to Route:
```php
// In controller, place cursor on route name and press <leader>lg
return redirect()->route('dashboard');
// → Opens routes/web.php and highlights the dashboard route

// Or use <leader>lrc
Route::get('/users', [UserController::class, 'index']);
// → Opens the route definition
```

#### 3. Navigate to Controller:
```php
// In routes file, place cursor on UserController and press <leader>lg
Route::get('/users', UserController::class);
// → Opens app/Http/Controllers/UserController.php

// In blade or PHP files
use App\Http\Controllers\UserController;
// Place cursor on UserController and press <leader>lg
```

### What Laravel Plugin Can Navigate To:

- **Views**: `view('name')` → Blade files
- **Routes**: `route('name')` → Route definitions
- **Config**: `config('app.name')` → Config files
- **Translations**: `__('auth.failed')` → Language files
- **Controllers**: `UserController::class` → Controller files
- **Models**: `User::class` → Model files
- **Environment**: `env('APP_NAME')` → .env file

### Requirements:

1. Treesitter PHP parser must be installed:
   ```vim
   :TSInstall php
   ```

2. Make sure you're in a Laravel project directory

3. The plugin needs to index your Laravel files first

### Troubleshooting:

If navigation still doesn't work:

1. Check if the plugin is loaded: `:LaravelStatus`
2. Make sure you're in a Laravel project (look for artisan file)
3. Try using the command directly: `:LaravelGoto`
4. Check if treesitter PHP parser is installed: `:TSInstallInfo php`

### Difference Between `gd` and `<leader>lg`:

- **`gd`** (LSP Go to Definition):
  - Uses PHP Language Server (Intelephense)
  - Only works for standard PHP code
  - Doesn't understand Laravel magic functions
  - Shows "No locations found" for Laravel patterns

- **`<leader>lg`** (Laravel Smart Navigation):
  - Uses Laravel.nvim plugin
  - Understands Laravel's dynamic functions
  - Parses view names, route names, etc.
  - Works with all Laravel-specific patterns
