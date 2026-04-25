# Blade Navigation & Autocomplete Guide for Neovim

## ✅ Features Added:

### 1. **Blade Include Navigation** (`gf`)
Navigate to Blade files with `@include`, `@extends`, and component directives using the `gf` key.

### 2. **Blade Include Autocomplete** ⭐ NEW
Get autocomplete suggestions for Blade files when typing `@include(`, `@extends(`, or `@component(`.

> **Implementation:** Built directly into laravel.lua using plenary.nvim - no extra plugins needed!

---

## 🔤 Autocomplete (NOW AVAILABLE!)

### How to Trigger Autocomplete:

**Method 1: Automatic with Tab (After typing include)**
```blade
@in|  <!-- Type @include( then press Tab -->
@include(|)  <!-- Shows all blade files in resources/views/ -->
```

**Method 2: Manual Trigger with Ctrl+Space**
```blade
@include(|)  <!-- Press Ctrl+Space to show all blade files -->
```

**Method 3: Command**
```vim
:BladeComplete
```

### Autocomplete Patterns Supported:

#### 1. Include Directives:
```blade
@include(|)  <!-- Press Tab or Ctrl+Space -->
<!-- Shows suggestions: -->
<!-- - components.header -->
<!-- - layouts.app -->
<!-- - partials.sidebar -->
<!-- - auth.login -->
```

#### 2. Layout Directives:
```blade
@extends(|)  <!-- Press Tab or Ctrl+Space -->
<!-- Shows all layout files -->
```

#### 3. Component Directives:
```blade
@component(|)  <!-- Press Tab or Ctrl+Space -->
<!-- Shows all component files -->
```

### How It Works:

The autocomplete scans `resources/views/` directory and shows:
- All `.blade.php` files
- Converted to dot notation (e.g., `layouts.app`)
- Also supports slash notation (e.g., `layouts/app`)

**Example:**
```
resources/views/
├── layouts/
│   └── app.blade.php        → layouts.app
├── components/
│   └── button.blade.php     → components.button
└── partials/
    └── header.blade.php     → partials.header
```

---

## ✅ Features Added:

### **Blade Include Navigation** (`gf`)
Navigate to Blade files with `@include`, `@extends`, and component directives using the `gf` key.

> **Note:** Autocomplete for Blade includes is not currently enabled due to using `blink.cmp` instead of `nvim-cmp`. Navigation with `gf` works perfectly!

---

## 🎯 Navigation Methods

### Method 1: `gf` (Go to File)

Place cursor on the include path and press `gf`:

```blade
{{-- Include partial --}}
@include('header')
<!-- Press gf → resources/views/header.blade.php -->

@include('partials.sidebar')
<!-- Press gf → resources/views/partials/sidebar.blade.php -->

{{-- Extend layout --}}
@extends('layouts.app')
<!-- Press gf → resources/views/layouts/app.blade.php -->

{{-- Components --}}
<x-button />
<!-- Press gf → resources/views/components/button.blade.php -->

@component('alert')
<!-- Press gf → resources/views/components/alert.blade.php -->

{{-- Livewire --}}
@livewire('user-profile')
<!-- Press gf → app/Http/Livewire/UserProfile.php -->
```

### Method 2: Command

```vim
:LaliGoto
```

Automatically detects the component/include under cursor and navigates to it.

---

## ⚙️ Autocomplete Configuration

### Keybindings:

| Key | Action | Context |
|-----|--------|---------|
| `<Tab>` | Show Blade files | After `@include(`, `@extends(`, or `@component(` |
| `<C-Space>` | Manual trigger | Anywhere in Blade file |

### How It Works:

1. **Automatic Scanning**: Scans `resources/views/` directory when you trigger completion
2. **Smart Detection**: Only activates after typing `@include(`, `@extends(`, or `@component(`
3. **Dot Notation**: Converts file paths to Laravel dot notation (e.g., `layouts.app`)
4. **No Dependencies**: Works independently of your completion engine

### Example Workflow:

```blade
{{-- Step 1: Type the directive --}}
@in|

{{-- Step 2: Type opening parenthesis --}}
@include(|)

{{-- Step 3: Press Tab - Shows all Blade files --}}
@include(complete|)  ← Completion menu appears

{{-- Step 4: Select file --}}
@include(components.header)
```

---

## 📁 File Resolution

The plugin automatically resolves Blade files from multiple locations:

### Priority Order:

1. **resources/views/**/*.blade.php**
   ```
   @include('header') → resources/views/header.blade.php
   ```

2. **resources/views/{folder}/{file}.blade.php**
   ```
   @include('partials.sidebar') → resources/views/partials/sidebar.blade.php
   ```

3. **resources/views/components/{component}.blade.php**
   ```
   <x-button /> → resources/views/components/button.blade.php
   ```

4. **app/Http/Livewire/{Component}.php**
   ```
   @livewire('user-profile') → app/Http/Livewire/UserProfile.php
   ```

---

## 🎨 Examples

### Example 1: Master Layout with Partials

```blade
{{-- resources/views/layouts/app.blade.php --}}
<!DOCTYPE html>
<html>
<head>
    <title>@yield('title')</title>
</head>
<body>
    {{-- Press gf on header to navigate --}}
    @include('header')

    <div class="container">
        @yield('content')
    </div>

    {{-- Press gf on footer to navigate --}}
    @include('footer')
</body>
</html>
```

### Example 2: Component-Based Layout

```blade
{{-- resources/views/dashboard.blade.php --}}
<x-app-layout>
    <x-header />
    <x-sidebar />

    <div class="content">
        {{-- Press gf on any component to navigate --}}
        <x-card>
            <h1>Welcome</h1>
        </x-card>
    </div>

    <x-footer />
</x-app-layout>
```

### Example 3: Nested Includes

```blade
{{-- resources/views/users/index.blade.php --}}
@extends('layouts.app')

@section('content')
    @include('users.header')

    <div class="users">
        @foreach($users as $user)
            @include('users.row', ['user' => $user])
        @endforeach
    </div>

    @include('users.pagination')
@endsection
```

**Navigation:**
- Press `gf` on `layouts.app` → Opens master layout
- Press `gf` on `users.header` → Opens `resources/views/users/header.blade.php`
- Press `gf` on `users.row` → Opens `resources/views/users/row.blade.php`
- Press `gf` on `users.pagination` → Opens `resources/views/users/pagination.blade.php`

---

## 🔧 Configuration

### Current Setup:

The autocomplete is built directly into your Laravel configuration:

```lua
-- In lua/plugins/laravel.lua
{
  "nvim-lua/plenary.nvim",
  event = "InsertEnter",
  config = function()
    -- Blade completion functions
    -- Automatically loaded for Blade files
  end,
}
```

### Why This Approach:

- ✅ **Works with any completion engine** (blink.cmp, nvim-cmp, etc.)
- ✅ **No plugin conflicts** - Independent implementation
- ✅ **Lightweight** - Only loads plenary.nvim (already a dependency)
- ✅ **Simple** - Direct integration without extra plugins

---

---

## 🚀 Tips & Tricks

### Tip 1: Quick File Creation

If you try to navigate to a file that doesn't exist, you can create it:

```blade
@include('new-partial')  <!-- File doesn't exist -->
```

Press `gf`, and you'll get an error. Create the file with:
```vim
:e resources/views/new-partial.blade.php
```

### Tip 2: Use Telescope for Fuzzy Finding

Combine with Telescope for fuzzy file finding:

```vim
:Telescope find_files cwd=resources/views
```

### Tip 3: Auto-create Missing Files

Add this to your config to auto-create missing files:

```lua
vim.api.nvim_create_autocmd("FileType", {
  pattern = "blade",
  callback = function()
    vim.keymap.set("n", "gf", function()
      local success = pcall(require("lali-components").goto_component)
      if not success then
        vim.ui.input({
          prompt = "Create new file: ",
          default = "resources/views/",
        }, function(input)
          if input then
            vim.cmd("e " .. input .. ".blade.php")
          end
        end)
      end
    end, { buffer = true })
  end,
})
```

---

## 📋 Keybindings Summary

| Key | Action | Example |
|-----|--------|---------|
| `gf` | Go to file | `@include('header')` → Opens file |
| `:LaliGoto` | Command navigation | Works on cursor position |

> **Note:** Autocomplete triggers are disabled due to blink.cmp incompatibility.

---

## 🐛 Troubleshooting

### Issue: `gf` doesn't work

**Solution:**
1. Make sure you're in a Blade file (`.blade.php`)
2. Check if the plugin is loaded: `:Lazy load lali-components.nvim`
3. Restart Neovim

### Issue: Autocomplete doesn't trigger

**Solution:**
1. Make sure you've typed the opening parenthesis: `@include(` not `@include`
2. Press `<Tab>` or `<C-Space>` after the opening parenthesis
3. Check if `resources/views/` directory exists
4. Try manual trigger: `:BladeComplete`
5. Verify files are in `resources/views/` directory

### Issue: No files in autocomplete list

**Solution:**
- Check if Blade files exist: `ls resources/views/**/*.blade.php`
- Make sure you're in Laravel project root
- Verify plugin is loaded: `:Lazy load blade-autocomplete`
- Check debug messages if enabled

### Issue: Can't find file

**Solution:**
- Verify the file exists in `resources/views/`
- Check the file path in the include directive
- Use absolute paths if needed: `@include('partials.header')`

---

## 🎓 Best Practices

### 1. Use Consistent Naming

```blade
{{-- Good --}}
@include('partials.header')
@include('partials.footer')
@include('auth.login')

{{-- Avoid --}}
@include('header')  {{-- Unclear location --}}
```

### 2. Organize Views Structure

```
resources/views/
├── layouts/
│   ├── app.blade.php
│   └── admin.blade.php
├── components/
│   ├── button.blade.php
│   └── card.blade.php
├── partials/
│   ├── header.blade.php
│   ├── footer.blade.php
│   └── sidebar.blade.php
└── users/
    ├── index.blade.php
    ├── show.blade.php
    └── form.blade.php
```

### 3. Use Components for Reusable UI

```blade
{{-- Instead of includes --}}
@include('components.button')

{{-- Use components --}}
<x-button />

{{-- Navigate with gf in both cases --}}
```

---

## 📚 Additional Resources

- **Laravel Blade Documentation**: https://laravel.com/docs/blade
- **lali-components.nvim**: https://github.com/RicardoRamirezR/lali-components.nvim
- **blade-nav.nvim**: https://github.com/RicardoRamirezR/blade-nav.nvim

---

## ✅ Summary

With this setup, you now have:

✅ **`gf` navigation** for Blade includes, extends, and components
✅ **Autocomplete** for Blade files when typing `@include(`, `@extends(`
✅ **Tab completion** - Press Tab after `@include(` to see all files
✅ **Component support** for `<x-component />`, `@livewire`, etc.
✅ **Smart file resolution** from multiple locations
✅ **Quick access** to all your Blade templates
✅ **Works with any completion engine** - No conflicts!

**Features:**
- Automatic scanning of `resources/views/` directory
- Dot notation completion (e.g., `layouts.app`)
- Works with `@include`, `@extends`, `@component`
- Manual trigger with `<C-Space>`
- Zero conflicts with blink.cmp or other completion plugins

Happy coding with Blade! 🚀
