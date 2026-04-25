-- Konfigurasi indentasi untuk berbagai file types
-- PHP: 4 spaces, JavaScript/TypeScript: 2 spaces, dll

return {
  -- Plugin utama untuk Treesitter
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      -- Ensure PHP parser is installed
      opts.ensure_installed = opts.ensure_installed or {}
      table.insert(opts.ensure_installed, "php")

      -- Configure indentation for PHP
      opts.indent = opts.indent or {}
      opts.indent.enable = true
    end,
  },

  -- Plugin untuk mengatur indentasi per filetype
  {
    "LazyVim/LazyVim",
    event = "VeryLazy",
    config = function()
      -- PHP indentasi: 4 spaces
      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "php", "blade", "phtml" },
        callback = function()
          vim.opt_local.tabstop = 4
          vim.opt_local.shiftwidth = 4
          vim.opt_local.softtabstop = 4
          vim.opt_local.expandtab = true
          vim.opt_local.smartindent = true
        end,
        desc = "PHP indentation: 4 spaces",
      })

      -- JavaScript/TypeScript: 2 spaces
      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "javascript", "typescript", "javascriptreact", "typescriptreact", "vue", "svelte" },
        callback = function()
          vim.opt_local.tabstop = 2
          vim.opt_local.shiftwidth = 2
          vim.opt_local.softtabstop = 2
          vim.opt_local.expandtab = true
          vim.opt_local.smartindent = true
        end,
        desc = "JS/TS indentation: 2 spaces",
      })

      -- HTML/CSS: 2 spaces
      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "html", "css", "scss", "less" },
        callback = function()
          vim.opt_local.tabstop = 2
          vim.opt_local.shiftwidth = 2
          vim.opt_local.softtabstop = 2
          vim.opt_local.expandtab = true
          vim.opt_local.smartindent = true
        end,
        desc = "HTML/CSS indentation: 2 spaces",
      })

      -- JSON/YAML: 2 spaces
      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "json", "yaml", "yml" },
        callback = function()
          vim.opt_local.tabstop = 2
          vim.opt_local.shiftwidth = 2
          vim.opt_local.softtabstop = 2
          vim.opt_local.expandtab = true
          vim.opt_local.smartindent = true
        end,
        desc = "JSON/YAML indentation: 2 spaces",
      })

      -- Lua: 2 spaces (standard)
      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "lua" },
        callback = function()
          vim.opt_local.tabstop = 2
          vim.opt_local.shiftwidth = 2
          vim.opt_local.softtabstop = 2
          vim.opt_local.expandtab = true
          vim.opt_local.smartindent = true
        end,
        desc = "Lua indentation: 2 spaces",
      })

      -- Python: 4 spaces (PEP 8)
      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "python" },
        callback = function()
          vim.opt_local.tabstop = 4
          vim.opt_local.shiftwidth = 4
          vim.opt_local.softtabstop = 4
          vim.opt_local.expandtab = true
          vim.opt_local.smartindent = true
        end,
        desc = "Python indentation: 4 spaces",
      })

      -- Rust/Go/C/C++: 4 spaces
      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "rust", "go", "c", "cpp", "java" },
        callback = function()
          vim.opt_local.tabstop = 4
          vim.opt_local.shiftwidth = 4
          vim.opt_local.softtabstop = 4
          vim.opt_local.expandtab = true
          vim.opt_local.smartindent = true
        end,
        desc = "Rust/Go/C/C++ indentation: 4 spaces",
      })

      -- Shell/Makefile: Use tabs (8 spaces)
      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "sh", "bash", "make", "makefile" },
        callback = function()
          vim.opt_local.tabstop = 8
          vim.opt_local.shiftwidth = 8
          vim.opt_local.softtabstop = 8
          vim.opt_local.expandtab = false  -- Use real tabs
          vim.opt_local.smartindent = true
        end,
        desc = "Shell/Makefile indentation: tabs",
      })
    end,
  },
}
