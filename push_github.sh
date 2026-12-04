#!/usr/bin/env bash
set -e
REPO="${1:-lumma-ioc-check}"
MSG="${2:-Update script and IoC signatures}"
URL="https://github.com/rafipecintadunia-android/${REPO}.git"
git remote set-url origin "$URL" 2>/dev/null || git remote add origin "$URL"
git add .
if ! git diff-index --quiet HEAD -- 2>/dev/null; then
    git commit -m "$MSG"
fi
git push -u origin main
