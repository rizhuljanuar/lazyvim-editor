-- Advanced debugging untuk melacak modifikasi file
-- Load dengan: :source /root/.config/nvim/lua/plugins/advanced-debug.lua

local M = {}

-- Track semua autocmd BufWritePre/Post
vim.api.nvim_create_user_command("ListAutocmds", function()
  print("═══════════════════════════════════════════════")
  print("🔍 All BufWritePre/Post Autocmds")
  print("═══════════════════════════════════════════════")

  local autocmds = vim.api.nvim_get_autocmds({
    event = { "BufWritePre", "BufWritePost" },
  })

  if #autocmds == 0 then
    print("✅ No BufWritePre/Post autocmds found")
  else
    for _, autocmd in ipairs(autocmds) do
      local event = autocmd.event
      local pattern = autocmd.pattern or "*"
      local group_name = autocmd.group_name or "default"
      local desc = autocmd.desc or ""
      local callback = autocmd.callback
      local command = autocmd.command

      print(string.format("\n[%s] %s", event, pattern))
      print(string.format("  Group: %s", group_name))
      if desc ~= "" then
        print(string.format("  Desc: %s", desc))
      end
      if callback then
        print(string.format("  Callback: %s", tostring(callback)))
      end
      if command then
        print(string.format("  Command: %s", command))
      end
    end
  end

  print("═══════════════════════════════════════════════")
end, { desc = "List all BufWritePre/Post autocmds" })

-- Comprehensive save tracker
vim.api.nvim_create_user_command("TrackSave", function()
  local filepath = vim.fn.expand("%:p")

  -- Get buffer content BEFORE save
  local lines_before = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  local content_before = table.concat(lines_before, "\n")
  local hash_before = vim.fn.sha256(content_before)

  print("🔍 Tracking save operation...")
  print("📁 File: " .. vim.fn.expand("%:t"))
  print("🔐 Hash before: " .. string.sub(hash_before, 1, 16))

  -- Track changes to buffer
  vim.api.nvim_create_autocmd("BufWritePost", {
    once = true,
    callback = function()
      -- Small delay to let file write complete
      vim.defer_fn(function()
        -- Read file back from disk
        local file = io.open(filepath, "r")
        if not file then
          print("❌ Cannot read file after save")
          return
        end
        local content_after = file:read("*a")
        file:close()

        local hash_after = vim.fn.sha256(content_after)

        print("🔐 Hash after:  " .. string.sub(hash_after, 1, 16))

        if hash_before == hash_after then
          print("✅ SUCCESS: File unchanged!")
        else
          print("❌ FAILURE: File was modified during save!")
          print("\n🔍 Detailed analysis:")

          -- Compare line by line
          local lines_after = {}
          for line in content_after:gmatch("[^\n]+") do
            table.insert(lines_after, line)
          end

          print("   Lines before: " .. #lines_before)
          print("   Lines after:  " .. #lines_after)

          -- Check for EOF newline
          local has_eof_before = content_before:sub(-1) == "\n"
          local has_eof_after = content_after:sub(-1) == "\n"

          print("   EOF newline before: " .. tostring(has_eof_before))
          print("   EOF newline after:  " .. tostring(has_eof_after))

          -- Check for CRLF
          local has_crlf_before = content_before:find("\r") ~= nil
          local has_crlf_after = content_after:find("\r") ~= nil

          print("   Contains CRLF before: " .. tostring(has_crlf_before))
          print("   Contains CRLF after:  " .. tostring(has_crlf_after))

          -- Show hex dump of last 50 bytes
          print("\n📊 Last 50 bytes (hex):")
          local last_bytes = content_after:sub(-50)
          local hex = ""
          for i = 1, #last_bytes do
            local byte = string.byte(last_bytes, i)
            hex = hex .. string.format("%02x ", byte)
            if i % 16 == 0 then
              print("   " .. hex)
              hex = ""
            end
          end
          if hex ~= "" then
            print("   " .. hex)
          end

          -- Show git diff
          print("\n📊 Git diff:")
          local git_diff = vim.fn.system("git diff --no-ext-diff " .. vim.fn.shellescape(filepath))
          if git_diff == "" then
            print("   (No git diff shown)")
          else
            -- Print first 20 lines of diff
            local diff_lines = vim.split(git_diff, "\n")
            for i = 1, math.min(20, #diff_lines) do
              print("   " .. diff_lines[i])
            end
            if #diff_lines > 20 then
              print("   ... (" .. (#diff_lines - 20) .. " more lines)")
            end
          end
        end
      end, 100)
    end,
  })
end, { desc = "Comprehensive save tracking with detailed analysis" })

-- Test write with different methods
vim.api.nvim_create_user_command("TestWrites", function()
  local filepath = vim.fn.expand("%:p")
  local filename = vim.fn.expand("%:t")

  print("═══════════════════════════════════════════════")
  print("🧪 Testing Different Write Methods")
  print("═══════════════════════════════════════════════")
  print("📁 File: " .. filename)

  -- Get initial hash
  local hash_initial = vim.fn.system("sha256sum " .. vim.fn.shellescape(filepath)):match("^%w+")
  print("🔐 Initial hash: " .. string.sub(hash_initial, 1, 16))

  -- Test 1: Normal write
  print("\n[Test 1] Normal write (:w)")
  vim.cmd("silent! write")
  vim.cmd("silent! checktime")  -- Reload file from disk
  local hash_after_w = vim.fn.system("sha256sum " .. vim.fn.shellescape(filepath)):match("^%w+")
  print("   Hash after: " .. string.sub(hash_after_w, 1, 16))
  print("   Result: " .. (hash_initial == hash_after_w and "✅ Unchanged" or "❌ Modified"))

  -- Test 2: Noautocmd write
  print("\n[Test 2] Noautocmd write (:noautocmd write)")
  vim.cmd("silent! noautocmd write")
  vim.cmd("silent! checktime")
  local hash_after_noautocmd = vim.fn.system("sha256sum " .. vim.fn.shellescape(filepath)):match("^%w+")
  print("   Hash after: " .. string.sub(hash_after_noautocmd, 1, 16))
  print("   Result: " .. (hash_initial == hash_after_noautocmd and "✅ Unchanged" or "❌ Modified"))

  -- Test 3: Check git status
  print("\n[Test 3] Git status check")
  local git_status = vim.fn.system("git status --porcelain " .. vim.fn.shellescape(filepath))
  if git_status == "" then
    print("   ✅ Git: File unchanged")
  else
    print("   ❌ Git: File modified")
    print("   Status: " .. git_status)
  end

  print("\n═══════════════════════════════════════════════")
  print("💡 Conclusion:")
  if hash_initial == hash_after_w then
    print("   ✅ Normal write does NOT modify file")
    print("   → Issue might be git detection, not actual modification")
  else
    print("   ❌ Normal write DOES modify file")
    if hash_initial == hash_after_noautocmd then
      print("   → Autocmd is causing the modification")
      print("   → Run :ListAutocmds to see what's running")
    else
      print("   → Even noautocmd modifies file")
      print("   → Issue is with Neovim's file writing, not autocmds")
    end
  end
  print("═══════════════════════════════════════════════")
end, { desc = "Test different write methods to identify the issue" })

-- Show all buffer options that affect file writing
vim.api.nvim_create_user_command("ShowBufferOptions", function()
  print("═══════════════════════════════════════════════")
  print("⚙️  Buffer Options (File Writing)")
  print("═══════════════════════════════════════════════")

  local options = {
    "fileformat",
    "fileencoding",
    "endofline",
    "fixendofline",
    "binary",
    "bomb",
    "textmode",
    "filetype",
  }

  for _, opt in ipairs(options) do
    local value = vim.opt_local[opt]:get()
    print(string.format("  %-20s = %s", opt, tostring(value)))
  end

  print("\n" .. "═══════════════════════════════════════════════")
end, { desc = "Show buffer options related to file writing" })

return M
