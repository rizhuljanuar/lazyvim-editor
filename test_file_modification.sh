#!/bin/bash

# Test script untuk melacak modifikasi file
# Gunakan: bash test_file_modification.sh

set -e

TEST_FILE="/tmp/nvim_git_test.txt"
NEOVIM_CONFIG="/root/.config/nvim"

echo "========================================"
echo "🧪 Git File Modification Test"
echo "========================================"
echo ""

# Setup test git repo
TEST_DIR=$(mktemp -d)
cd "$TEST_DIR"
git init
git config user.email "test@example.com"
git config user.name "Test User"

# Create test file dengan berbagai skenario
echo "Creating test files..."

# Test 1: File tanpa trailing newline
printf "line1\nline2\nline3" > test_no_eof.txt
git add test_no_eof.txt
git commit -m "Initial commit"

echo ""
echo "========================================"
echo "Test 1: File tanpa EOF newline"
echo "========================================"
echo "Content: 'line1\\nline2\\nline3' (no trailing newline)"
echo ""

# Get original hash
HASH_BEFORE=$(sha256sum test_no_eof.txt | awk '{print $1}')
echo "SHA256 before: ${HASH_BEFORE:0:16}"

# Open in nvim and save without changes
nvim -u "$NEOVIM_CONFIG/init.lua" \
  -c "e test_no_eof.txt" \
  -c "lua vim.cmd('TrackSave')" \
  -c "w" \
  -c "q" \
  --headless

# Get hash after
HASH_AFTER=$(sha256sum test_no_eof.txt | awk '{print $1}')
echo "SHA256 after:  ${HASH_AFTER:0:16}"

if [ "$HASH_BEFORE" == "$HASH_AFTER" ]; then
  echo "✅ File unchanged"
else
  echo "❌ File was modified!"
  echo ""
  echo "Git diff:"
  git diff test_no_eof.txt || true
fi

echo ""
echo "Git status:"
git status --short

# Cleanup
cd /
rm -rf "$TEST_DIR"

echo ""
echo "========================================"
echo "Test completed"
echo "========================================"
