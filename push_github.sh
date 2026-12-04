#!/usr/bin/env bash
set -euo pipefail

# Konfigurasi repositori
GITHUB_USER="rafi-pecinta-android"
REPO_NAME="${1:-lumma-ioc-check}"
BRANCH="main"
COMMIT_MSG="${2:-Update script and IoC signatures}"
REMOTE_URL="https://github.com{GITHUB_USER}/${REPO_NAME}.git"

echo "[*] Memeriksa direktori kerja Git..."
if [ ! -d ".git" ]; then
    echo "[!] Repositori Git belum diinisialisasi. Menjalankan git init..."
    git init -b "$BRANCH"
    git remote add origin "$REMOTE_URL"
fi

# Pastikan URL remote mengarah ke akun yang benar
CURRENT_REMOTE=$(git remote get-url origin 2>/dev/null || echo "")
if [ "$CURRENT_REMOTE" != "$REMOTE_URL" ]; then
    echo "[*] Mengatur remote origin ke: $REMOTE_URL"
    git remote set-url origin "$REMOTE_URL" 2>/dev/null || git remote add origin "$REMOTE_URL"
fi

echo "[*] Menambahkan semua perubahan file..."
git add .

# Cek apakah ada perubahan yang perlu di-commit
if git diff-index --quiet HEAD -- 2>/dev/null; then
    echo "[+] Tidak ada perubahan baru untuk di-commit. Working tree bersih."
    exit 0
fi

echo "[*] Melakukan commit dengan pesan: \"$COMMIT_MSG\""
git commit -m "$COMMIT_MSG"

echo "[*] Melakukan push ke branch $BRANCH..."
git push -u origin "$BRANCH"

echo "[+] Selesai! Berhasil di-push ke $REMOTE_URL"
