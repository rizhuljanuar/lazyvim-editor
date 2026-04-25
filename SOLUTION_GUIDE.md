# 🛡️ Panduan Lengkap: Mencegah Modifikasi File Otomatis di LazyVim

## 🔍 Masalah Utama

File selalu terdeteksi *modified* oleh `git status` setelah disimpan, meskipun tidak ada perubahan manual pada teks.

## 🎯 Penyebab yang Sudah Diantisipasi

Konfigurasi Anda SUDAH sangat baik dalam mencegah modifikasi:

✅ **Conform.nvim** - Sudah dinonaktifkan (`format_on_save = false`)
✅ **LSP Formatting** - Sudah dimatikan untuk PHP
✅ **EOF Newline** - Sudah dinonaktifkan (`fixendofline = false`)
✅ **Autoformat Global** - Sudah dimatikan (`vim.g.autoformat = false`)

## 🚨 Penyebab Masalah yang Mungkin Tersisa

### 1. **EditorConfig**
File `.editorconfig` di proyek bisa override pengaturan Neovim Anda:
```ini
# Contoh .editorconfig yang mungkin ada di proyek
[*]
insert_final_newline = true    # ← INI yang bikin git detect change!
trim_trailing_whitespace = true
end_of_line = lf
```

**Solusi:** Plugin baru `lua/plugins/no-auto-modify.lua` sudah menonaktifkan EditorConfig sepenuhnya.

### 2. **LSP Formatting untuk JavaScript/TypeScript**
LSP servers seperti `tsserver`, `eslint`, `volar` mungkin masih melakukan formatting otomatis.

**Solusi:** Plugin baru sudah menonaktifkan formatting untuk SEMUA LSP servers.

### 3. **Conform.nvim Formatters untuk JS/TS**
Default formatters untuk JavaScript/TypeScript mungkin masih aktif.

**Solusi:** Plugin baru sudah mengosongkan semua formatters untuk JS/TS.

## 📋 Langkah Troubleshooting

### Step 1: Restart Neovim dengan Konfigurasi Baru

```bash
cd ~/.config/nvim
nvim
```

LazyVim akan otomatis mendeteksi plugin baru dan menginstalnya.

### Step 2: Uji dengan File Test

```vim
" Buka file test yang sudah dibuat
:e test_git_file.txt

" Cek formatters yang aktif
:ShowFormatters

" Simpan file
:w

" Keluar
:q
```

Lalu di terminal:
```bash
git status
```

**Hasil yang diharapkan:** `nothing to commit, working tree clean`

### Step 3: Jika Masih Bermasalah

Jalankan perintah diagnostic ini:

```vim
" 1. Cek formatters untuk buffer saat ini
:ConformInfo

" 2. Cek LSP clients
:LspInfo

" 3. Tracking modifikasi saat save
:DebugSave
" lalu tekan :w

" 4. Lihat detail file
:DebugFile

" 5. Lihat git diff
:GDiffWhitespace
```

### Step 4: Cek EditorConfig di Proyek

```bash
# Cek apakah ada .editorconfig di proyek
find . -name ".editorconfig" -type f

# Jika ada, lihat isinya
cat .editorconfig
```

Jika ada file `.editorconfig`, Anda bisa:
- **Opsional:** Menonaktifkan EditorConfig (sudah dilakukan oleh plugin baru)
- **ATAU:** Edit `.editorconfig` untuk menghapus `insert_final_newline = true`

## 🛠️ Perintah-perintah Baru yang Tersedia

### `:ShowFormatters`
Menampilkan semua formatters yang aktif untuk buffer saat ini:
```vim
:ShowFormatters
```
Output:
```
═══════════════════════════════════════════════
📝 Active Formatters
═══════════════════════════════════════════════
✅ No conform.nvim formatters active

─── LSP Formatting ───
✅ No LSP formatting capabilities enabled

─── Autoformat Settings ───
vim.g.autoformat: false
vim.b.autoformat: false
```

### `:DebugSave`
Melacak apakah file berubah saat disimpan:
```vim
:DebugSave
:w
```
Output:
```
📊 Tracking file modification...
✅ File preserved exactly as-is
```

### `:DebugFile`
Menampilkan detail lengkap tentang file:
```vim
:DebugFile
```
Output termasuk:
- Ukuran dan modifikasi time
- Buffer settings (fileformat, endofline, dll)
- Analisis whitespace
- Git diff

### `:GDiffWhitespace`
Menampilkan git diff dengan highlight whitespace:
```vim
:GDiffWhitespace
```

### `:W`
Perintah save yang aman (melewati semua autocmds):
```vim
:W
```
Ini sama dengan `:noautocmd write` - menulis file TANPA menjalankan autocmd apapun.

## 🔧 Cara Menggunakan Perintah Safe Write

### Metode 1: Gunakan `:W` (Recommended)

Ganti `:w` dengan `:W` untuk save yang aman:
```vim
:W    " Save tanpa modifikasi otomatis
```

### Metode 2: Keymap `<leader>w`

Konfigurasi Anda sudah menambahkan keymap:
```vim
<leader>w    " Safe write (no autocmd)
<leader>ww   " Normal write (with autocmd)
```

### Metode 3: Perintah Langsung

```vim
:noautocmd write    " Save tanpa autocmd
```

## 📝 Konfigurasi Baru yang Ditambahkan

### File: `lua/plugins/no-auto-modify.lua`

Plugin ini melakukan:

1. **Menonaktifkan EditorConfig** sepenuhnya
2. **Mengosongkan semua Conform.nvim formatters** untuk:
   - JavaScript/TypeScript
   - PHP/Blade
   - CSS/SCSS/Less
   - JSON/HTML
   - Vue/Svelte
3. **Menonaktifkan LSP formatting** untuk SEMUA servers
4. **Memastikan autoformat = false** secara global

### Update: `lua/config/options.lua`

Menambahkan pencegahan LSP formatting di autocmd `BufWritePre`:
```lua
-- NONAKTIFKAN formatting dari LSP manapun
local clients = vim.lsp.get_active_clients({ bufnr = 0 })
for _, client in ipairs(clients) do
  client.server_capabilities.documentFormattingProvider = false
  client.server_capabilities.documentRangeFormattingProvider = false
end
```

## 🎯 Solusi untuk Setiap Language

### JavaScript / TypeScript (Node.js, Bun, Nuxt, Svelte)

**Penyebab:**
- ESLint/TSServer formatting otomatis
- Conform.nvim formatters (prettier, eslint_d)

**Solusi:**
- Plugin baru sudah menonaktifkan SEMUA formatters untuk JS/TS
- LSP formatting sudah dimatikan untuk semua servers

### PHP / Laravel

**Penyebab:**
- Pint / PHP CS Fixer
- Intelephense formatting

**Solusi:**
- Sudah dinonaktifkan di `lua/plugins/php.lua`
- Conform formatters sudah dikosongkan
- LSP formatting sudah dimatikan

### Semua File Types

**Solusi Universal:**
- EditorConfig dinonaktifkan
- EOF newline modification dimatikan
- LSP formatting dimatikan global
- Conform.nvim format-on-save dimatikan

## ✅ Checklist Verifikasi

Sebelum menyimpulkan masalah selesai, pastikan:

- [ ] Restart Neovim setelah menambahkan plugin baru
- [ ] Jalankan `:ShowFormatters` - pastikan TIDAK ada formatters aktif
- [ ] Coba `:DebugSave` dan `:w` - pastikan "File preserved exactly as-is"
- [ ] Test dengan `git status` - pastikan "working tree clean"
- [ ] Test dengan file JavaScript/PHP - pastikan sama bersihnya
- [ ] Cek `.editorconfig` di proyek jika masih ada masalah

## 🚀 Troubleshooting Lanjutan

### Jika Masih Ada Masalah Setelah Semua Ini

1. **Cek autocmd apa yang berjalan:**
```vim
:au BufWritePre
:au BufWritePost
```

2. **Verbose logging untuk Conform.nvim:**
```vim
:ConformInfo
```

3. **Cek modified state:**
```vim
" Sebelum save
:echo getmod()

" Setelah save (jika berubah, ada yang memodifikasi)
:w
:echo getmod()
```

4. **Gunakan verbose command:**
```vim
:verbose w
```
Ini akan menampilkan semua autocmd yang dijalankan.

5. **Debug mode:**
```vim
:verb set ei?
:set ei=all   " Matikan SEMUA autocmd sementara
:w            " Coba save
:set ei=      " Kembalikan ke normal
```
Jika dengan `ei=all` file tidak berubah, berarti penyebabnya adalah autocmd.

## 📚 Referensi

- LazyVim Formatting Docs: https://www.lazyvim.org/plugins/formatting
- Conform.nvim Docs: https://github.com/stevearc/conform.nvim
- Neovim Autocmds: `:h autocmd`
- Vim Options EOF: `:h fixendofline`

## 🎉 Hasil Akhir yang Diharapkan

Setelah semua konfigurasi ini diterapkan:

```bash
# Buka file apa saja
nvim file.php

# Edit tidak melakukan apa-apa, langsung save
:w

# Keluar
:q

# Cek git - seharusnya BERSIH
git status
# Output: nothing to commit, working tree clean
```

## 💡 Tips Tambahan

### 1. Gunakan `:W` untuk Save Aman

Jika Anda ingin 100% yakin file tidak berubah:
```vim
:W    " Ini melewati SEMUA autocmds
```

### 2. Cek Perubahan Sebelum Commit

Selalu cek diff sebelum commit:
```bash
git diff
git diff --ws-error-highlight=all
```

### 3. Gunakan .gitattributes (Opsional)

Jika ingin memaksa line endings di level git:

**Buat file `.gitattributes`:**
```
* text eol=lf
*.php text eol=lf
*.js text eol=lf
*.css text eol=lf
```

**Lalu jalankan:**
```bash
git add --renormalize .
```

### 4. Global Git Config (Opsional)

```bash
# Matikan autocrlf untuk line ending konsisten
git config --global core.autocrlf input
```

---

**Dokumentasi ini dibuat berdasarkan konfigurasi LazyVim Anda yang sudah ada dan diperkuat dengan plugin tambahan untuk memastikan file TIDAK pernah termodifikasi secara otomatis.**
