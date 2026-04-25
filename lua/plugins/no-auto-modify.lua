-- Plugin untuk mencegah modifikasi file otomatis
-- Terutama untuk JavaScript, TypeScript, PHP, dan file lainnya

return {
  -- Nonaktifkan EditorConfig jika ada
  {
    "gpanders/editorconfig.nvim",
    enabled = false,  -- MATIKAN EditorConfig sepenuhnya
  },

  -- Nonaktifkan LSP formatting untuk semua servers
  {
    "neovim/nvim-lspconfig",
    opts = {
      -- Nonaktifkan formatting untuk SEMUA LSP servers
      on_attach = function(client, bufnr)
        -- Matikan formatting capabilities untuk SEMUA LSP clients
        client.server_capabilities.documentFormattingProvider = false
        client.server_capabilities.documentRangeFormattingProvider = false
      end,
    },
  },

  -- Pastikan Conform.nvim TIDAK melakukan format-on-save
  {
    "stevearc/conform.nvim",
    optional = true,
    opts = function(_, opts)
      -- Nonaktifkan format-on-save untuk SEMUA filetypes
      opts.format_on_save = false
      opts.format_after_save = false

      -- Pastikan tidak ada default formatters yang aktif
      opts.formatters_by_ft = opts.formatters_by_ft or {}

      -- Nonaktifkan formatters untuk JavaScript/TypeScript
      opts.formatters_by_ft.javascript = {}
      opts.formatters_by_ft.typescript = {}
      opts.formatters_by_ft.javascriptreact = {}
      opts.formatters_by_ft.typescriptreact = {}
      opts.formatters_by_ft.vue = {}
      opts.formatters_by_ft.svelte = {}

      -- Nonaktifkan formatters untuk PHP (sudah di php.lua tapi untuk jaga)
      opts.formatters_by_ft.php = {}
      opts.formatters_by_ft.blade = {}

      -- Nonaktifkan formatters untuk CSS/SCSS
      opts.formatters_by_ft.css = {}
      opts.formatters_by_ft.scss = {}
      opts.formatters_by_ft.less = {}

      -- Nonaktifkan formatters untuk JSON/HTML
      opts.formatters_by_ft.json = {}
      opts.formatters_by_ft.html = {}
    end,
  },

  -- Nonaktifkan autoformat global
  {
    "LazyVim/LazyVim",
    opts = function(_, opts)
      -- Nonaktifkan autoformat global
      opts.autoformat = false
    end,
  },
}


