#!/usr/bin/env -S nvim -l

-- Test script to verify file preservation
-- Run with: nvim -l test_whitespace.lua

local uv = vim.loop
local test_file = "/tmp/nvim_test.txt"

-- Create test file with specific content
local content = "line1\nline2\nline3"  -- NO trailing newline
local file = io.open(test_file, "w")
file:write(content)
file:close()

print("Created test file:", test_file)
print("Content: " .. content:gsub("\n", "\\n"))

-- Get file hash before
local hash_before = vim.fn.system("sha256sum " .. test_file):match("^%w+")
print("SHA256 before: " .. hash_before)

-- Simulate opening and saving in Neovim
vim.cmd("e " .. test_file)
vim.cmd("w")  -- Normal save

-- Get file hash after
local hash_after = vim.fn.system("sha256sum " .. test_file):match("^%w+")
print("SHA256 after:  " .. hash_after)

if hash_before == hash_after then
  print("✅ SUCCESS: File unchanged!")
else
  print("❌ FAILURE: File was modified!")
  print("\nDiff:")
  print(vim.fn.system("diff -u /dev/stdin /dev/stdin <<< '" .. content .. "'"))
end

-- Cleanup
os.remove(test_file)
vim.cmd("q!")
