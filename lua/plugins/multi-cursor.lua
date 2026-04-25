return {
  -- vim-visual-multi for multi-cursor editing like VSCode
  {
    "mg979/vim-visual-multi",
    event = "VeryLazy",
    init = function()
      -- Configure vim-visual-multi keymaps
      vim.g.VM_maps = {
        -- Ctrl+D to select next occurrence of word under cursor (like VSCode)
        ["Find Under"] = "<C-d>",
        ["Find Subword Under"] = "<C-d>",

        -- Additional useful mappings
        ["Select All"] = "<leader>mA", -- Select all occurrences
        ["Start Regex Search"] = "<leader>m/", -- Start regex search
        ["Add Cursor Down"] = "<C-Down>", -- Add cursor below
        ["Add Cursor Up"] = "<C-Up>", -- Add cursor above
        ["Add Cursor At Pos"] = "<leader>m+", -- Add cursor at position

        -- Visual mode mappings
        ["Visual Regex"] = "<leader>m/",
        ["Visual All"] = "<leader>mA",
        ["Visual Add"] = "<leader>ma",
        ["Visual Find"] = "<leader>mf",
        ["Visual Cursors"] = "<leader>mc",
      }

      -- Configure behavior
      vim.g.VM_set_statusline = 0 -- Don't modify statusline
      vim.g.VM_silent_exit = 1 -- Exit silently
      vim.g.VM_show_warnings = 0 -- Don't show warnings
      vim.g.VM_theme = "iceblue" -- Set theme

      -- Enable mouse support
      vim.g.VM_mouse = 1
    end,
    config = function()
      -- Additional configuration after plugin loads
      -- Set highlight colors for multi-cursor
      vim.cmd([[highlight VM_Cursor ctermbg=yellow ctermfg=black guibg=#ffff00 guifg=#000000]])
      vim.cmd([[highlight VM_Extend ctermbg=green ctermfg=black guibg=#00ff00 guifg=#000000]])
    end,
  },
}
