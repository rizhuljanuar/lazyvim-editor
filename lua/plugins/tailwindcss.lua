-- Enhanced TailwindCSS configuration
return {
  -- Import LazyVim TailwindCSS extras for comprehensive Tailwind support
  { import = "lazyvim.plugins.extras.lang.tailwind" },

  -- Configure TailwindCSS Language Server
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      -- Enable TailwindCSS language server
      if opts.servers then
        opts.servers.tailwindcss = opts.servers.tailwindcss or {
          filetypes = {
            "aspnetcorerazor",
            "astro",
            "astro-markdown",
            "blade",
            "django-html",
            "htmldjango",
            "edge",
            "eelixir",
            "elixir",
            "ejs",
            "erb",
            "eruby",
            "gohtml",
            "haml",
            "handlebars",
            "hbs",
            "html",
            "htmlangular",
            "html-eex",
            "heex",
            "jade",
            "leaf",
            "liquid",
            "markdown",
            "mdx",
            "mustache",
            "njk",
            "nunjucks",
            "php",
            "razor",
            "slim",
            "twig",
            "vue",
            "svelte",
            "javascript",
            "javascriptreact",
            "typescript",
            "typescriptreact",
            "jsx",
            "tsx",
          },
          settings = {
            tailwindCSS = {
              validate = true,
              lint = {
                cssConflict = "warning",
                invalidApply = "error",
                invalidConfigPath = "error",
                invalidScreen = "error",
                invalidTailwindDirective = "error",
                invalidVariant = "error",
                recommendedVariantOrder = "warning",
              },
              experimental = {
                classRegex = {
                  { "clsx\\(([^)]*)\\)", "(?:'|\"|`)([^']*)(?:'|\"|`)" },
                  { "classnames\\(([^)]*)\\)", "'([^']*)'" },
                  { "cva\\(([^)]*)\\)", "[\"'`]([^\"'`]*).*?[\"'`]" },
                  { "cn\\(([^)]*)\\)", "(?:'|\"|`)([^']*)(?:'|\"|`)" },
                },
              },
            },
          },
        }
      end
    end,
  },

  -- Ensure TailwindCSS language server is available
  {
    "mason-org/mason-lspconfig.nvim",
    opts = function(_, opts)
      -- Ensure TailwindCSS language server is installed
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, { "tailwindcss" })
    end,
  },

  -- Treesitter configuration for better syntax highlighting
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      vim.list_extend(opts.ensure_installed or {}, {
        "css",
        "scss",
        "html",
      })
    end,
  },

  -- Add TailwindCSS class completion and color highlighting
  {
    "NvChad/nvim-colorizer.lua",
    opts = {
      filetypes = {
        "html",
        "css",
        "scss",
        "javascript",
        "javascriptreact",
        "typescript",
        "typescriptreact",
        "vue",
        "svelte",
        "astro",
      },
      user_default_options = {
        tailwind = true,
        tailwindcss = true,
      },
    },
  },
}
