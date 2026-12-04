#!/usr/bin/env bash
set -euo pipefail

GH_USER="rafi-pecinta-android"
REPO_NAME="lumma-ioc-check"
REMOTE_URL="https://github.com/${GH_USER}/${REPO_NAME}.git"
MSG="${1:-Add deobfuscate_check.py and update repository}"

if [ ! -d .git ]; then
  git init -b main
else
  git branch -M main
fi

if git remote get-url origin >/dev/null 2>&1; then
  git remote set-url origin "$REMOTE_URL"
else
  git remote add origin "$REMOTE_URL"
fi

git status
git add .
git commit -m "$MSG"
git push -u origin main
