<h1 align="center">Neovim Configuration</h1>

<p align="center">
  A feature-rich <a href="https://neovim.io/">Neovim</a> setup built on top of <a href="https://github.com/LazyVim/LazyVim">LazyVim</a>, tailored for full-stack web development with first-class support for <strong>Laravel/PHP</strong>, <strong>TypeScript</strong>, <strong>Vue</strong>, <strong>Angular</strong>, and <strong>Tailwind CSS</strong>.
</p>

---

## Overview

This configuration transforms Neovim into a modern IDE-like experience while preserving the speed and flexibility that Neovim is known for. It comes preconfigured with VSCode-like keybindings, intelligent autocompletion, multi-cursor editing, and deep framework integrations — designed to feel familiar to developers transitioning from VSCode.

## Features

- **LazyVim Foundation** — Built on [LazyVim](https://lazyvim.github.io/) for a stable, well-structured base with sensible defaults
- **VSCode-like Keybindings** — `Ctrl+C/V/X/Z` for clipboard operations, `Ctrl+D` for multi-cursor, `Ctrl+/` for toggling comments, `Alt+Arrow` to move lines, and more
- **Multi-Cursor Editing** — Powered by [vim-visual-multi](https://github.com/mg979/vim-visual-multi) with `Ctrl+D` to select next occurrence (VSCode-style)
- **Auto-formatting Disabled by Default** — Prevents unintended file modifications; manual formatting is available on demand
- **System Clipboard Integration** — Seamless copy/paste with the system clipboard across all modes

## Language & Framework Support

| Language / Framework | LSP | Plugins | Features |
|---|---|---|---|
| **PHP / Laravel** | Intelephense | laravel.nvim, blade-nav.nvim, lali-components.nvim | Artisan commands, Blade navigation (`gf`), Blade autocomplete, route/controller navigation |
| **TypeScript / JavaScript** | vtsls | LazyVim TS extras | Inlay hints, organize imports, source definition navigation, file references |
| **Vue** | Volar + vtsls | LazyVim Vue extras | Vue TypeScript plugin integration, SFC support |
| **Angular** | Angular LS | LazyVim Angular extras | Angular Language Server, TypeScript plugin integration |
| **Tailwind CSS** | Tailwind CSS LS | nvim-colorizer.lua | Class completion, color highlighting, `clsx`/`cva`/`cn` regex support |
| **Blade Templates** | Tree-sitter Blade | blade-nav.nvim | Syntax highlighting, `@include`/`@extends` autocomplete, `gf` navigation |

## Plugin Highlights

| Plugin | Purpose |
|---|---|
| [lazy.nvim](https://github.com/folke/lazy.nvim) | Plugin manager |
| [blink.cmp](https://github.com/Saghen/blink.cmp) | Autocompletion engine |
| [telescope.nvim](https://github.com/nvim-telescope/telescope.nvim) | Fuzzy finder (files, grep, buffers) |
| [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) | Syntax highlighting and text objects |
| [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) | Language Server Protocol configuration |
| [conform.nvim](https://github.com/stevearc/conform.nvim) | Code formatting (Pint, blade-formatter) |
| [gitsigns.nvim](https://github.com/lewis6991/gitsigns.nvim) | Git decorations in the sign column |
| [diffview.nvim](https://github.com/sindrets/diffview.nvim) | Git diff viewer and file history |
| [git-conflict.nvim](https://github.com/akinsho/git-conflict.nvim) | Git conflict resolution |
| [flash.nvim](https://github.com/folke/flash.nvim) | Fast navigation with labels |
| [trouble.nvim](https://github.com/folke/trouble.nvim) | Diagnostics list |
| [noice.nvim](https://github.com/folke/noice.nvim) | Enhanced UI for messages and notifications |
| [which-key.nvim](https://github.com/folke/which-key.nvim) | Keybinding discovery popup |
| [rose-pine](https://github.com/rose-pine/neovim) | Default colorscheme |
| [nvim-colorizer.lua](https://github.com/NvChad/nvim-colorizer.lua) | Color highlighting (Tailwind-aware) |
| [grug-far.nvim](https://github.com/MagicDuck/grug-far.nvim) | Search and replace across the project |

## Keybindings

### General

| Key | Mode | Action |
|---|---|---|
| `<leader>w` | Normal | Safe write (no autocmd) |
| `<C-s>` | Normal / Insert / Visual | Save file |
| `<C-a>` | Normal / Visual / Insert | Select all |
| `<C-c>` | Visual | Copy to system clipboard |
| `<C-v>` | Normal / Insert | Paste from system clipboard |
| `<C-x>` | Visual | Cut to system clipboard |
| `<C-z>` | Normal / Insert | Undo |
| `<C-y>` | Normal / Insert | Redo |
| `<C-/>` | Normal / Visual | Toggle comment |
| `<C-d>` | Normal | Multi-cursor: select next occurrence |

### Line Movement

| Key | Mode | Action |
|---|---|---|
| `<M-k>` / `<M-PageUp>` | Normal / Visual / Insert | Move line/selection up |
| `<M-j>` / `<M-PageDown>` | Normal / Visual / Insert | Move line/selection down |
| `<C-M-h>` | Normal / Visual | Dedent (move left) |
| `<C-M-l>` | Normal / Visual | Indent (move right) |

### Window Navigation

| Key | Action |
|---|---|
| `<C-h>` | Go to left window |
| `<C-j>` | Go to lower window |
| `<C-k>` | Go to upper window |
| `<C-l>` | Go to right window |

### Laravel

| Key | Action |
|---|---|
| `<leader>la` | Artisan commands |
| `<leader>lc` | Composer commands |
| `<leader>lr` | Laravel routes |
| `<leader>lm` | Laravel make |
| `<leader>ls` | Laravel status |
| `<leader>lg` | Laravel go to definition |
| `<leader>lv` | Laravel go to view |
| `gf` (in Blade files) | Navigate to Blade include/component |

### Git

| Key | Action |
|---|---|
| `<leader>gd` | Open Diffview |
| `<leader>gc` | Close Diffview |
| `<leader>gh` | File history |

### Search

| Key | Action |
|---|---|
| `<leader>se` | Find `.env` files |
| `<leader>sE` | Search in `.env` files |
| `<leader>sB` | File browser (Telescope) |

## Project Structure

```
~/.config/nvim/
├── init.lua                    # Entry point — bootstraps lazy.nvim and LazyVim
├── lua/
│   ├── config/
│   │   ├── lazy.lua            # Plugin manager setup
│   │   ├── options.lua         # Editor options and VSCode-like keymaps
│   │   ├── keymaps.lua         # Custom keybindings
│   │   └── autocmds.lua        # Custom autocommands
│   └── plugins/
│       ├── angular.lua          # Angular framework support
│       ├── colorscheme.lua      # Colorscheme configuration (rose-pine, tokyonight, solarized-osaka)
│       ├── conflict.lua         # Git conflict resolution
│       ├── debug.lua            # Debug utilities for indentation and whitespace
│       ├── diffview.lua         # Git diff viewer
│       ├── env.lua              # .env file visibility and syntax highlighting
│       ├── file-browser.lua     # Telescope file browser extension
│       ├── laravel.lua          # Laravel/Blade integration
│       ├── multi-cursor.lua     # Multi-cursor editing (vim-visual-multi)
│       ├── php.lua              # PHP LSP and formatting (Intelephense, Pint)
│       ├── tailwindcss.lua      # Tailwind CSS support
│       ├── typescript.lua       # TypeScript/JavaScript with vtsls
│       └── vue.lua              # Vue.js support
├── stylua.toml                  # StyLua formatter configuration
├── .neoconf.json                # Neoconf LSP settings
└── lazy-lock.json               # Locked plugin versions
```

## Prerequisites

- [Neovim](https://neovim.io/) >= 0.9.0
- [Git](https://git-scm.com/) >= 2.19.0
- A [Nerd Font](https://www.nerdfonts.com/) (for icons)
- [lazy.nvim](https://github.com/folke/lazy.nvim) (auto-installed on first launch)

### Recommended (auto-installed via Mason)

- `intelephense` — PHP language server
- `vtsls` — TypeScript language server
- `tailwindcss` — Tailwind CSS language server
- `angularls` — Angular language server
- `vue-language-server` — Vue language server
- `pint` — Laravel PHP formatter
- `blade-formatter` — Blade template formatter

## Installation

1. Back up your existing Neovim configuration (if any):

   ```bash
   mv ~/.config/nvim ~/.config/nvim.bak
   mv ~/.local/share/nvim ~/.local/share/nvim.bak
   ```

2. Clone this repository:

   ```bash
   git clone https://github.com/<your-username>/nvim-config.git ~/.config/nvim
   ```

3. Launch Neovim — plugins will be automatically installed on first run:

   ```bash
   nvim
   ```

## Customization

All configuration lives under `lua/plugins/`. Each file is a self-contained module that returns a LazyVim plugin spec:

- To **add** a plugin, create a new `.lua` file in `lua/plugins/`
- To **override** a LazyVim default, modify the corresponding file in `lua/plugins/`
- To **change options**, edit `lua/config/options.lua`
- To **change keybindings**, edit `lua/config/keymaps.lua`

## License

Licensed under the [Apache License 2.0](LICENSE).
