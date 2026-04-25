return {
  -- Add PHP LSP support for better autocomplete
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        intelephense = {
          filetypes = { "php", "blade" },
          settings = {
            intelephense = {
              files = {
                maxSize = 5000000,
              },
              -- DISABLE all formatting to prevent file modifications
              format = {
                enable = false,
              },
            },
          },
          -- Disable LSP formatting capabilities
          capabilities = {},
          on_attach = function(client, bufnr)
            -- Disable formatting from this LSP
            client.server_capabilities.documentFormattingProvider = false
            client.server_capabilities.documentRangeFormattingProvider = false
          end,
        },
      },
    },
  },
  {
    "stevearc/conform.nvim",
    optional = true,
    opts = function(_, opts)
      opts.formatters_by_ft = opts.formatters_by_ft or {}
      -- Use stop_after_first instead of nested {} syntax
      opts.formatters_by_ft.php = { "pint", "php_cs_fixer", stop_after_first = true }
      opts.formatters_by_ft.blade = { "blade-formatter" }

      -- COMPLETELY disable auto-formatting
      opts.format_on_save = false
      opts.format_after_save = false

      -- Never format automatically
      opts.log_level = vim.log.levels.DEBUG
    end,
  },
}
