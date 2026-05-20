#!/bin/bash
set -e

MSG="${1:-}"

echo "=== Status ==="
git status

if [ -z "$MSG" ]; then
    echo ""
    echo "=== Mensaje del commit ==="
    read -p "> " MSG
fi

git add -A
git commit -m "$MSG"

echo ""
echo "=== Commit creado. Revisa y haz push manualmente ==="
echo "git push origin main"
