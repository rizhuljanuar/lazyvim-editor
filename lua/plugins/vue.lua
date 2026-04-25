-- Enhanced VueJS configuration
return {
  -- Import LazyVim Vue extras for comprehensive Vue support
  { import = "lazyvim.plugins.extras.lang.vue" },

  -- Configure vtsls with Vue TypeScript plugin integration
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      -- Add Vue filetype to vtsls
      if opts.servers and opts.servers.vtsls then
        table.insert(opts.servers.vtsls.filetypes, "vue")
        
        -- Configure Vue TypeScript plugin
        opts.servers.vtsls.settings = opts.servers.vtsls.settings or {}
        opts.servers.vtsls.settings.vtsls = opts.servers.vtsls.settings.vtsls or {}
        opts.servers.vtsls.settings.vtsls.tsserver = opts.servers.vtsls.settings.vtsls.tsserver or {}
        opts.servers.vtsls.settings.vtsls.tsserver.globalPlugins = opts.servers.vtsls.settings.vtsls.tsserver.globalPlugins or {}
        
        table.insert(opts.servers.vtsls.settings.vtsls.tsserver.globalPlugins, {
          name = "@vue/typescript-plugin",
          location = vim.fn.stdpath("data") .. "/lazy/vue-language-server/node_modules/@vue/language-server",
          languages = { "vue" },
          configNamespace = "typescript",
          enableForWorkspaceTypeScriptVersions = true,
        })
      end
    end,
  },

  -- Ensure Vue language server is available
  {
    "mason-org/mason-lspconfig.nvim",
    opts = function(_, opts)
      -- Ensure Vue language server is installed
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, { "vuels" })
    end,
  },

  -- Treesitter configuration for Vue
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      vim.list_extend(opts.ensure_installed or {}, {
        "vue",
        "javascript",
        "typescript",
        "tsx",
        "jsx",
      })
    end,
  },
}
