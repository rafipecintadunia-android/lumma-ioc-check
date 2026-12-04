#!/usr/bin/env bash
set -euo pipefail

REPO_NAME="${1:-lumma-ioc-check}"
COMMIT_MSG="${2:-Update script and IoC signatures}"
BRANCH="main"
REMOTE_URL="https://github.com{REPO_NAME}.git"

echo "[*] Mengecek konfigurasi Git..."
if [ ! -d ".git" ]; then
    git init -b "$BRANCH"
fi

# Perbaiki dan pastikan URL remote selalu valid
if git remote get-url origin >/dev/null 2>&1; then
    git remote set-url origin "$REMOTE_URL"
else
    git remote add origin "$REMOTE_URL"
fi

echo "[*] Menambahkan perubahan file..."
git add .

if git diff-index --quiet HEAD -- 2>/dev/null; then
    echo "[+] Tidak ada perubahan untuk di-commit. Semua sudah terbaru."
else
    echo "[*] Melakukan commit: $COMMIT_MSG"
    git commit -m "$COMMIT_MSG"
fi

echo "[*] Melakukan push ke $REMOTE_URL ($BRANCH)..."
git push -u origin "$BRANCH"

echo "[+] Selesai! Berhasil di-push."
