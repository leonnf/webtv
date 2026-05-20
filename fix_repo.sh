#!/bin/bash
set -e

cd "$(dirname "$0")"

rmdir webtv-panel 2>/dev/null || true

git init
git add -A
git status

echo ""
echo "Todo listo. Solo falta commitear y pushear:"
echo "  git commit -m \"Initial commit\""
echo "  git remote add origin https://github.com/leonnf/webtv.git"
echo "  git branch -M main"
echo "  git push -u origin main"
