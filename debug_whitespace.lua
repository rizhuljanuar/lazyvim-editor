-- Debug script: Check what's modifying files on save
-- Usage: :source /root/.config/nvim/debug_whitespace.lua

local M = {}

function M.check_file_modifications()
  local filepath = vim.fn.expand("%:p")
  local filename = vim.fn.expand("%:t")

  -- Get file stats before save
  local stats_before = vim.fn.getfsize(filepath)
  local mtime_before = vim.fn.getftime(filepath)

  -- Read last 100 bytes to check EOF
  local last_bytes_before = vim.fn.system("tail -c 100 " .. vim.fn.shellescape(filepath) .. " | od -An -tx1")

  print("=== File Debug Info: " .. filename .. " ===")
  print("Path: " .. filepath)
  print("Size: " .. stats_before .. " bytes")
  print("mtime: " .. mtime_before)
  print("\nLast 100 bytes (hex):")
  print(last_bytes_before)

  -- Check current buffer settings
  print("\n=== Buffer Settings ===")
  print("fileformat: " .. vim.bo.fileformat)
  print("fileencoding: " .. vim.bo.fileencoding)
  print("endofline: " .. tostring(vim.bo.endofline))
  print("fixendofline: " .. tostring(vim.bo.fixendofline))
  print("binary: " .. tostring(vim.bo.binary))

  -- Check for trailing whitespace
  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  local trailing_lines = {}
  for i, line in ipairs(lines) do
    if line:match("%s$") then
      table.insert(trailing_lines, i)
    end
  end

  if #trailing_lines > 0 then
    print("\n⚠️  Lines with trailing whitespace: " .. table.concat(trailing_lines, ", "))
  else
    print("\n✅ No trailing whitespace found")
  end

  -- Check EOF newline
  local last_line = lines[#lines]
  local has_eof_newline = vim.api.nvim_buf_get_lines(0, -2, -1, false)[1] == ""
  print("EOF newline: " .. tostring(has_eof_newline))

  -- List active autocmds for BufWritePre
  print("\n=== Active BufWritePre Autocmds ===")
  local autocmds = vim.api.nvim_get_autocmds({
    event = "BufWritePre",
    pattern = filename,
  })

  if #autocmds == 0 then
    print("None found")
  else
    for _, au in ipairs(autocmds) do
      print("- " .. (au.desc or tostring au.callback))
    end
  end

  -- Check LSP formatting
  print("\n=== LSP Capabilities ===")
  local clients = vim.lsp.get_active_clients({ bufnr = 0 })
  for _, client in ipairs(clients) do
    local fmt = client.server_capabilities.documentFormattingProvider
    local range_fmt = client.server_capabilities.documentRangeFormattingProvider
    print(client.name .. ":")
    print("  Formatting: " .. tostring(fmt))
    print("  Range Formatting: " .. tostring(range_fmt))
  end

  print("\n=== Git Diff Preview ===")
  local git_diff = vim.fn.system("git diff --ws-error-highlight=all " .. vim.fn.shellescape(filepath))
  if git_diff == "" then
    print("No git diff - file unchanged in git")
  else
    print(git_diff)
  end
end

function M.setup_autocmd()
  -- Track modifications on save
  vim.api.nvim_create_autocmd("BufWritePre", {
    callback = function()
      local filepath = vim.fn.expand("%:p")
      local hash_before = vim.fn.system("sha256sum " .. vim.fn.shellescape(filepath)):match("^%w+")
      vim.b.hash_before = hash_before
    end,
  })

  vim.api.nvim_create_autocmd("BufWritePost", {
    callback = function()
      local filepath = vim.fn.expand("%:p")
      local hash_after = vim.fn.system("sha256sum " .. vim.fn.shellescape(filepath)):match("^%w+")

      if vim.b.hash_before and vim.b.hash_before ~= hash_after then
        print("⚠️  File was MODIFIED during save!")
        print("Before: " .. vim.b.hash_before)
        print("After:  " .. hash_after)
      else
        print("✅ File preserved exactly")
      end
    end,
  })
end

-- Create user command
vim.api.nvim_create_user_command("DebugFile", function()
  M.check_file_modifications()
end, { desc = "Debug file modifications" })

vim.api.nvim_create_user_command("DebugSave", function()
  M.setup_autocmd()
  print("Debug save tracking enabled. Save a file to see if it changes.")
end, { desc = "Enable save modification tracking" })

print("Debug commands loaded:")
print("  :DebugFile  - Show detailed file info")
print("  :DebugSave - Track modifications during save")

return M
