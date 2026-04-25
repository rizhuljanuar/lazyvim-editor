-- Solusi aman untuk mencegah EditorConfig memodifikasi file
-- TANPA memblokir save

return {
  -- Nonaktifkan EditorConfig plugin
  {
    "gpanders/editorconfig.nvim",
    enabled = false,
  },

  -- Setup autocmds untuk override EditorConfig saat file dibuka
  {
    "LazyVim/LazyVim",
    event = "VeryLazy",
    config = function()
      -- Matikan EditorConfig secara global
      vim.g.editorconfig = false

      -- Hapus autocmds EditorConfig jika ada
      pcall(function()
        vim.api.nvim_create_augroup("nvim.editorconfig", { clear = true })
      end)

      -- Override pengaturan saat file dibuka (Bukan saat save)
      vim.api.nvim_create_autocmd("BufReadPost", {
        pattern = "*",
        callback = function()
          -- Matikan EditorConfig untuk buffer ini
          vim.b.editorconfig = false

          -- Set pengaturan file writing
          -- Ini dilakukan saat file dibuka, bukan saat save
          vim.opt_local.endofline = false
          vim.opt_local.fixendofline = false
          vim.opt_local.fileformat = "unix"
        end,
        desc = "Override EditorConfig settings when file opens",
      })
    end,
  },
}
