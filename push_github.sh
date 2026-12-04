#!/usr/bin/env bash
set -e

REPO="lumma-ioc-check"
if [ -n "$1" ]; then
    REPO="$1"
fi

MSG="Update script and IoC signatures"
if [ -n "$2" ]; then
    MSG="$2"
fi

URL="https://github.com"

git remote set-url origin "$URL" 2>/dev/null || git remote add origin "$URL"
git add .

if ! git diff-index --quiet HEAD -- 2>/dev/null; then
    git commit -m "$MSG"
fi

git push -u origin main
