return {
  -- Make .env files visible and searchable
  {
    "nvim-telescope/telescope.nvim",
    opts = function(_, opts)
      -- Add .env files to telescope file search
      -- By default, telescope ignores dotfiles, so we need to configure it
      local telescope = require("telescope")

      -- Configure telescope to show hidden files including .env
      opts.defaults = opts.defaults or {}
      opts.defaults.file_ignore_patterns = opts.defaults.file_ignore_patterns or {}

      -- Remove .env from ignore patterns if it exists
      local new_ignore_patterns = {}
      for _, pattern in ipairs(opts.defaults.file_ignore_patterns) do
        if pattern ~= "%.env$" and pattern ~= "%.env.*" and pattern ~= "^%.env" then
          table.insert(new_ignore_patterns, pattern)
        end
      end
      opts.defaults.file_ignore_patterns = new_ignore_patterns
    end,
    keys = {
      -- Search for .env files in project
      {
        "<leader>se",
        function()
          require("telescope.builtin").find_files({
            hidden = true,
            search_file = ".env",
            no_ignore = true,
          })
        end,
        desc = "Find .env Files",
      },
      -- Grep/search content in .env files
      {
        "<leader>sE",
        function()
          require("telescope.builtin").live_grep({
            hidden = true,
            no_ignore = true,
            glob_pattern = ".env*",
            search_dirs = { "." },
          })
        end,
        desc = "Search in .env Files",
      },
    },
  },

  -- Add env file syntax highlighting
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      -- Add bash parser for .env files (basic highlighting)
      vim.list_extend(opts.ensure_installed, {
        "bash",
      })
    end,
  },

  -- Configure .env file type detection
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function()
      -- Add filetype detection for .env files
      vim.filetype.add({
        extension = {
          env = "sh",
        },
        pattern = {
          [".*%.env%..*"] = "sh",
          [".*%.env"] = "sh",
        },
        filename = {
          [".env"] = "sh",
          [".env.local"] = "sh",
          [".env.production"] = "sh",
          [".env.development"] = "sh",
          [".env.testing"] = "sh",
          [".env.staging"] = "sh",
        },
      })

      -- Auto-detect .env files and set syntax
      vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
        pattern = { ".env", ".env.*", "*.env" },
        callback = function()
          vim.opt.filetype = "sh"
          vim.opt.syntax = "sh"

          -- Set .env specific highlighting
          vim.cmd([[
            syntax match envComment "^#.*" contains=@Spell
            syntax match envVariable "^\zs[^=]*\ze=" contains=@NoSpell
            syntax match envValue "=\zs.*\ze$" contains=@Spell,@NoSpell

            highlight link envComment Comment
            highlight link envVariable Identifier
            highlight link envValue String
          ]])
        end,
      })
    end,
  },

  -- Enable neo-tree or nvim-tree to show .env files
  {
    "nvim-neo-tree/neo-tree.nvim",
    optional = true,
    opts = function(_, opts)
      -- Configure neo-tree to show hidden files
      opts.filesystem = opts.filesystem or {}
      opts.filesystem.filtered_items = opts.filesystem.filtered_items or {}
      opts.filesystem.filtered_items.visible = true
      opts.filesystem.filtered_items.hide_dotfiles = false
      opts.filesystem.filtered_items.hide_gitignored = false
      opts.filesystem.filtered_items.hide_by_name = opts.filesystem.filtered_items.hide_by_name or {}

      -- Remove .env from hide_by_name if it exists
      local new_hide_by_name = {}
      for _, name in ipairs(opts.filesystem.filtered_items.hide_by_name) do
        if name:sub(1, 4) ~= ".env" then
          table.insert(new_hide_by_name, name)
        end
      end
      opts.filesystem.filtered_items.hide_by_name = new_hide_by_name
    end,
  },

  -- Enable nvim-tree to show .env files
  {
    "nvim-tree/nvim-tree.lua",
    optional = true,
    opts = function(_, opts)
      -- Configure nvim-tree to show hidden files
      opts.filters = opts.filters or {}
      opts.filters.dotfiles = false
      opts.filters.custom = opts.filters.custom or {}

      -- Remove .env from custom filters if it exists
      local new_custom = {}
      for _, pattern in ipairs(opts.filters.custom) do
        if pattern ~= "%.env" and pattern ~= "%.env.*" then
          table.insert(new_custom, pattern)
        end
      end
      opts.filters.custom = new_custom
    end,
  },
}
