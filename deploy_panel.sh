#!/usr/bin/env bash
set -euo pipefail

SRC=/home/fabian/git/webtv/webtv-panel/panel
DST=/var/www/html/panel

echo "=== Instalando panel en Apache ==="
sudo mkdir -p "$DST"
sudo cp "$SRC/"*.html "$SRC/"*.css "$SRC/"*.js "$SRC/"*.json "$DST/"
sudo chown -R www-data:www-data "$DST"
sudo chmod -R 755 "$DST"

echo "  ✅ Instalado en $DST"
echo ""
echo "  Abrí en navegador: http://localhost/panel/"
echo "  O en la TV:        http://192.168.1.100/panel/"

echo ""
echo "=== Actualizando URL en la app Android ==="
cd /home/fabian/git/webtv/webtv-panel
sed -i 's|private const val URL = "http://192.168.1.100"|private const val URL = "http://192.168.1.100/panel/"|' \
    app/src/main/java/com/webtv/panel/MainActivity.kt

echo "  ✅ URL actualizada en MainActivity.kt"

echo ""
echo "=== Recompilando APK ==="
./gradlew assembleDebug 2>&1 | tail -5

echo ""
echo "=== APK listo ==="
ls -lh app/build/outputs/apk/debug/app-debug.apk
