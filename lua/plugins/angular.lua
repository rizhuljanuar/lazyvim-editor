-- Enhanced Angular configuration
return {
  -- Import LazyVim Angular extras for comprehensive Angular support
  { import = "lazyvim.plugins.extras.lang.angular" },

  -- Configure vtsls with Angular Language Server integration
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      -- Configure Angular TypeScript plugin
      if opts.servers and opts.servers.vtsls then
        opts.servers.vtsls.settings = opts.servers.vtsls.settings or {}
        opts.servers.vtsls.settings.vtsls = opts.servers.vtsls.settings.vtsls or {}
        opts.servers.vtsls.settings.vtsls.tsserver = opts.servers.vtsls.settings.vtsls.tsserver or {}
        opts.servers.vtsls.settings.vtsls.tsserver.globalPlugins = opts.servers.vtsls.settings.vtsls.tsserver.globalPlugins or {}
        
        table.insert(opts.servers.vtsls.settings.vtsls.tsserver.globalPlugins, {
          name = "@angular/language-server",
          location = vim.fn.stdpath("data") .. "/lazy/angular-language-server/node_modules/@angular/language-server",
          enableForWorkspaceTypeScriptVersions = false,
        })
      end

      -- Configure Angular Language Server
      if opts.servers then
        opts.servers.angularls = opts.servers.angularls or {}
        opts.servers.angularls.cmd = {
          "ngserver",
          "--stdio",
          "--tsProbeLocations",
          vim.fn.stdpath("data") .. "/lazy/angular-language-server",
          "--ngProbeLocations",
          vim.fn.stdpath("data") .. "/lazy/angular-language-server",
        }
      end
    end,
  },

  -- Ensure Angular language server is available
  {
    "mason-org/mason-lspconfig.nvim",
    opts = function(_, opts)
      -- Ensure Angular language server is installed
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, { "angularls" })
    end,
  },

  -- Treesitter configuration for Angular
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      vim.list_extend(opts.ensure_installed or {}, {
        "angular",
        "typescript",
        "typescript.tsx",
        "html",
        "css",
      })
    end,
  },

  -- Add Angular-specific keybindings
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      -- Add Angular component navigation
      opts.keys = opts.keys or {}
      vim.list_extend(opts.keys, {
        {
          "<leader>cg",
          function()
            vim.lsp.buf.code_action({
              apply = true,
              context = {
                only = { "ng.generateComponent" },
                diagnostics = {},
              },
            })
          end,
          desc = "Generate Angular Component",
        },
      })
    end,
  },
}
