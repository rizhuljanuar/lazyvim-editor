return {
  -- Install and configure blade-nav.nvim
  {
    "ricardoramirezr/blade-nav.nvim",
    dependencies = {
      "hrsh7th/nvim-cmp",
    },
    ft = { "blade", "php" },
    opts = {
      close_tag_on_complete = true,
    },
  },

  -- Blade include autocomplete - Simple version
  {
    "nvim-lua/plenary.nvim",
    event = "InsertEnter",
    config = function()
      -- Get all Blade files from resources/views
      local function get_blade_files()
        local views_dir = vim.fn.finddir("resources/views", vim.fn.getcwd() .. ";")

        if views_dir == "" then
          return {}
        end

        local blade_files = vim.fn.globpath(views_dir, "**/*.blade.php", true, true)

        local completions = {}
        for _, file in ipairs(blade_files) do
          local path = file:gsub(views_dir .. "/", "")
            :gsub("%.blade%.php$", "")
            :gsub("/", ".")

          table.insert(completions, path)
        end

        return completions
      end

      -- Show completion menu
      local function show_blade_completion()
        local blade_files = get_blade_files()

        if #blade_files > 0 then
          vim.fn.complete(vim.fn.col('.'), blade_files)
        else
          vim.notify("No Blade files found in resources/views/", vim.log.levels.WARN)
        end
      end

      -- Setup keybindings for Blade files
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "blade",
        callback = function()
          -- Map Tab to trigger completion after @include(, @extends(, etc.
          vim.keymap.set("i", "<Tab>", function()
            local line = vim.api.nvim_get_current_line()
            local col = vim.api.nvim_win_get_cursor(0)[2]
            local line_before_cursor = string.sub(line, 1, col)

            -- Trigger completion after @include(, @extends(, @component(
            if line_before_cursor:match("@include%([^']*$") or
               line_before_cursor:match("@extends%([^']*$") or
               line_before_cursor:match("@component%([^']*$") then
              show_blade_completion()
              return ""
            else
              return "<Tab>"
            end
          end, { buffer = true, expr = true })

          -- Manual trigger with Ctrl+Space
          vim.keymap.set("i", "<C-Space>", show_blade_completion,
            { buffer = true, desc = "Show Blade file completion" })
        end,
      })
    end,
  },

  -- Install lali-components.nvim for Blade include navigation (gf only)
  {
    "RicardoRamirezR/lali-components.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
    },
    ft = { "blade", "php" },
    opts = {
      -- Enable gf navigation for @include, @extends, @livewire, etc.
      navigate = true,
      -- Disable autocomplete since we use blink.cmp
      autocomplete = false,
    },
    config = function(_, opts)
      require("lali-components").setup(opts)

      -- Configure gf navigation for Blade includes
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "blade",
        callback = function()
          -- Map gf to navigate to Blade includes
          vim.keymap.set("n", "gf", function()
            require("lali-components").goto_component()
          end, { buffer = true, desc = "Go to Blade Component" })
        end,
      })
    end,
  },

  -- Install and configure laravel.nvim
  {
    "adibhanna/laravel.nvim",
    dependencies = {
      "MunifTanjim/nui.nvim",
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
    },
    keys = {
      { "<leader>la", ":Artisan<cr>", desc = "Laravel Artisan" },
      { "<leader>lc", ":Composer<cr>", desc = "Laravel Composer" },
      { "<leader>lr", ":LaravelRoute<cr>", desc = "Laravel Routes" },
      { "<leader>lm", ":LaravelMake<cr>", desc = "Laravel Make" },
      { "<leader>ls", ":LaravelStatus<cr>", desc = "Laravel Status" },
      -- Manual Laravel navigation commands (as backup)
      { "<leader>lg", ":LaravelGoto<cr>", desc = "Laravel Go to Definition" },
      { "<leader>lv", ":LaravelGoto view<cr>", desc = "Laravel Go to View" },
      { "<leader>lrc", ":LaravelGoto route<cr>", desc = "Laravel Go to Route/Controller" },
    },
    config = function()
      require("laravel").setup({
        notifications = true,
        debug = true, -- Enable debug to see what's happening
        keymaps = true, -- Enable default keymaps including gd override
        sail = {
          enabled = true,
          auto_detect = true,
        },
        -- Manual artisan path configuration (auto-detect if not set)
        artisan = {
          path = vim.fn.findfile("artisan", vim.fn.getcwd() .. ";"),
        },
      })
    end,
  },

  -- Configure nvim-cmp with blade-nav and laravel sources
  {
    "hrsh7th/nvim-cmp",
    dependencies = {
      "adibhanna/laravel.nvim",
      "ricardoramirezr/blade-nav.nvim",
    },
    opts = function(_, opts)
      -- Add Laravel and blade-nav completion sources
      -- Make sure laravel source is registered and available
      local cmp = require("cmp")

      -- Add sources to the beginning of the list so they appear first
      table.insert(opts.sources, 1, { name = "laravel", group_index = 1 })
      table.insert(opts.sources, 2, { name = "blade-nav", group_index = 1 })

      -- Add custom formatting for Laravel and blade-nav
      if not opts.formatting then
        opts.formatting = {}
      end

      local kind_icons = {
        BladeNav = "󰢻",
        Laravel = "󰫧",
      }

      -- Preserve the original format function
      local original_format = opts.formatting.format
        or function(entry, item)
          return item
        end

      opts.formatting.format = function(entry, item)
        -- Call original format first
        item = original_format(entry, item)

        -- Add custom icons
        if kind_icons[item.kind] then
          item.kind = kind_icons[item.kind] .. " " .. item.kind
        end

        -- Add icon based on source name
        if entry.source.name == "laravel" then
          item.menu = "[Laravel]"
        elseif entry.source.name == "blade-nav" then
          item.menu = "[Blade]"
        end

        return item
      end
    end,
  },

  -- Configure nvim-treesitter with blade parser
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      -- Add blade parser to ensure_installed
      vim.list_extend(opts.ensure_installed, {
        "blade",
        "php",
        "html",
      })

      -- Configure filetype for blade
      vim.filetype.add({
        pattern = {
          [".*%.blade%.php"] = "blade",
        },
      })
    end,
  },

  -- Add custom parser configuration for blade
  {
    "nvim-treesitter/nvim-treesitter",
    dependencies = {
      "EmranMR/tree-sitter-blade",
    },
    init = function()
      -- Add blade parser configuration after treesitter is loaded
      vim.api.nvim_create_autocmd("User", {
        pattern = "LazyLoad",
        callback = function(event)
          if event.data == "nvim-treesitter" then
            local parser_config = require("nvim-treesitter.parsers").get_parser_configs()

            if not parser_config.blade then
              parser_config.blade = {
                install_info = {
                  url = "https://github.com/EmranMR/tree-sitter-blade",
                  files = { "src/parser.c" },
                  branch = "main",
                },
                filetype = "blade",
              }
            end
          end
        end,
        once = true,
      })
    end,
  },
}