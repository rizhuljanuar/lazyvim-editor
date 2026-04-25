-- Debug commands for Git whitespace issues and indentation
-- Load with: :source /root/.config/nvim/lua/plugins/debug.lua

local M = {}

-- Show current indentation settings
vim.api.nvim_create_user_command("ShowIndent", function()
  print("═══════════════════════════════════════════════")
  print("📏 Indentation Settings")
  print("═══════════════════════════════════════════════")
  print("Filetype: " .. vim.bo.filetype)
  print("")
  print("Global Settings:")
  print("  tabstop     = " .. vim.opt.tabstop:get())
  print("  shiftwidth  = " .. vim.opt.shiftwidth:get())
  print("  softtabstop = " .. vim.opt.softtabstop:get())
  print("  expandtab   = " .. tostring(vim.opt.expandtab:get()))
  print("")
  print("Local Settings:")
  print("  tabstop     = " .. vim.bo.tabstop)
  print("  shiftwidth  = " .. vim.bo.shiftwidth)
  print("  softtabstop = " .. vim.bo.softtabstop)
  print("  expandtab   = " .. tostring(vim.bo.expandtab))
  print("═══════════════════════════════════════════════")
end, { desc = "Show current indentation settings" })

-- Set indentation for current buffer
vim.api.nvim_create_user_command("SetIndent", function(opts)
  local size = tonumber(opts.args)
  if not size or size < 1 or size > 8 then
    print("❌ Usage: :SetIndent <size> (1-8)")
    return
  end

  vim.opt_local.tabstop = size
  vim.opt_local.shiftwidth = size
  vim.opt_local.softtabstop = size
  vim.opt_local.expandtab = true

  print("✅ Indentation set to " .. size .. " spaces")
end, {
  nargs = 1,
  desc = "Set indentation size (1-8 spaces)"
})

-- Use tabs instead of spaces
vim.api.nvim_create_user_command("UseTabs", function(opts)
  local size = tonumber(opts.args) or 8

  vim.opt_local.tabstop = size
  vim.opt_local.shiftwidth = size
  vim.opt_local.softtabstop = size
  vim.opt_local.expandtab = false  -- Use real tabs

  print("✅ Using tabs (width=" .. size .. ")")
end, {
  nargs = "?",
  desc = "Use tabs instead of spaces"
})

-- Show detailed file analysis
vim.api.nvim_create_user_command("DebugFile", function()
  local filepath = vim.fn.expand("%:p")
  local filename = vim.fn.expand("%:t")

  print("═══════════════════════════════════════════════")
  print("📄 File: " .. filename)
  print("═══════════════════════════════════════════════")

  -- File info
  local size = vim.fn.getfsize(filepath)
  local mtime = vim.fn.getftime(filepath)

  -- Get hex dump of last 100 bytes
  local last_bytes = vim.fn.system("tail -c 100 " .. vim.fn.shellescape(filepath) .. " 2>/dev/null | od -An -tx1c | head -10")

  print("📍 Path: " .. filepath)
  print("📏 Size: " .. size .. " bytes")
  print("🕐 mtime: " .. os.date("%Y-%m-%d %H:%M:%S", mtime))

  -- Buffer settings
  print("\n─── Buffer Settings ───")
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

  print("\n─── Whitespace Analysis ───")
  if #trailing_lines > 0 then
    print("⚠️  Trailing whitespace on lines: " .. table.concat(trailing_lines, ", "))
  else
    print("✅ No trailing whitespace")
  end

  -- Check EOF newline
  local last_line = lines[#lines]
  local has_eof_newline = #lines > 0 and vim.api.nvim_buf_get_lines(0, -2, -1, false)[1] == ""
  print("EOF newline: " .. tostring(has_eof_newline))

  -- Check for CRLF
  local has_crlf = false
  for i, line in ipairs(lines) do
    if line:find("\r", 1, true) then
      has_crlf = true
      break
    end
  end
  print("Contains CRLF (\\r): " .. tostring(has_crlf))

  -- Last 100 bytes (hex)
  print("\n─── Last 100 Bytes (Hex) ───")
  print(last_bytes)

  -- Git diff
  print("\n─── Git Diff ───")
  local git_diff = vim.fn.system("git diff --ws-error-highlight=all " .. vim.fn.shellescape(filepath) .. " 2>/dev/null")
  if git_diff == "" then
    print("✅ No git diff - file unchanged in git")
  else
    print(git_diff)
  end

  print("═══════════════════════════════════════════════")
end, { desc = "Show detailed file analysis for debugging" })

-- Track modifications during save
vim.api.nvim_create_user_command("DebugSave", function()
  -- Create autocmds to track file hash
  vim.api.nvim_create_autocmd("BufWritePre", {
    once = true,
    callback = function()
      local filepath = vim.fn.expand("%:p")
      local hash = vim.fn.system("sha256sum " .. vim.fn.shellescape(filepath) .. " 2>/dev/null"):match("^%w+")
      vim.b.hash_before = hash
      print("📊 Tracking file modification...")
    end,
  })

  vim.api.nvim_create_autocmd("BufWritePost", {
    once = true,
    callback = function()
      local filepath = vim.fn.expand("%:p")
      local hash_after = vim.fn.system("sha256sum " .. vim.fn.shellescape(filepath) .. " 2>/dev/null"):match("^%w+")

      if vim.b.hash_before and vim.b.hash_before ~= hash_after then
        print("❌ File was MODIFIED during save!")
        print("   Before: " .. string.sub(vim.b.hash_before, 1, 8))
        print("   After:  " .. string.sub(hash_after, 1, 8))
        print("\nRun :DebugFile to see what changed")
      else
        print("✅ File preserved exactly as-is")
      end

      vim.b.hash_before = nil
    end,
  })

  print("🔍 Save tracking enabled. Save the file to see if it changes.")
end, { desc = "Track file modifications during save" })

-- Quick git diff command
vim.api.nvim_create_user_command("GDiffWhitespace", function()
  local filepath = vim.fn.expand("%:p")
  local cmd = "git diff --ws-error-highlight=all " .. vim.fn.shellescape(filepath)
  local output = vim.fn.system(cmd)

  if output == "" then
    print("✅ No git diff - file unchanged")
  else
    -- Show in floating window
    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.split(output, "\n"))

    local width = math.min(120, vim.o.columns - 10)
    local height = math.min(40, vim.o.lines - 10)
    local row = math.floor((vim.o.lines - height) / 2)
    local col = math.floor((vim.o.columns - width) / 2)

    vim.api.nvim_open_win(buf, true, {
      relative = "editor",
      width = width,
      height = height,
      row = row,
      col = col,
      style = "minimal",
      border = "rounded",
    })

    vim.bo.filetype = "diff"
    print("📊 Showing git diff - press q to close")
  end
end, { desc = "Show git diff with whitespace highlighting" })

-- Show active formatters
vim.api.nvim_create_user_command("ShowFormatters", function()
  print("═══════════════════════════════════════════════")
  print("📝 Active Formatters")
  print("═══════════════════════════════════════════════")

  -- Check conform.nvim
  local ok, conform = pcall(require, "conform")
  if ok then
    local formatters = conform.list_formatters_for_buffer()
    if #formatters > 0 then
      print("Conform.nvim formatters:")
      for _, fmt in ipairs(formatters) do
        local status = fmt.available and "✅" or "❌"
        print(string.format("  %s %s (%s)", status, fmt.name, fmt.exe or "N/A"))
      end
    else
      print("✅ No conform.nvim formatters active")
    end
  else
    print("ℹ️  conform.nvim not available")
  end

  -- Check LSP formatting
  print("\n─── LSP Formatting ───")
  local clients = vim.lsp.get_active_clients({ bufnr = 0 })
  if #clients > 0 then
    for _, client in ipairs(clients) do
      local fmt = client.server_capabilities.documentFormattingProvider
      local range_fmt = client.server_capabilities.documentRangeFormattingProvider
      local status = (fmt or range_fmt) and "⚠️ " or "✅ "
      print(string.format("%s%s: format=%s range=%s",
        status,
        client.name,
        tostring(fmt),
        tostring(range_fmt)))
    end
  else
    print("✅ No LSP clients active")
  end

  -- Check autoformat settings
  print("\n─── Autoformat Settings ───")
  print("vim.g.autoformat: " .. tostring(vim.g.autoformat))
  print("vim.b.autoformat: " .. tostring(vim.b.autoformat))
  print("vim.g.no_autoformat: " .. tostring(vim.g.no_autoformat))
  print("vim.b.no_autoformat: " .. tostring(vim.b.no_autoformat))

  print("═══════════════════════════════════════════════")
end, { desc = "Show active formatters and LSP capabilities" })

return M
