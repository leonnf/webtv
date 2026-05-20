#!/usr/bin/env bash
set -euo pipefail

ANDROID_HOME=/usr/lib/android-sdk
TMPDIR=/tmp/android-sdk-setup
mkdir -p $TMPDIR
cd $TMPDIR

echo "=== Bajando e instalando SDK components ==="

# -------------------------------------------------------
# Platforms android-34
# -------------------------------------------------------
if [ ! -d $ANDROID_HOME/platforms/android-34 ]; then
    echo ">>> platforms;android-34"
    curl -L -o platform-34.zip \
        "https://dl.google.com/android/repository/platform-34_r02.zip"
    rm -rf platform-34
    unzip -q platform-34.zip
    mkdir -p $ANDROID_HOME/platforms
    if [ -d platform-34 ]; then
        mv platform-34 $ANDROID_HOME/platforms/android-34
    elif [ -d android-34 ]; then
        mv android-34 $ANDROID_HOME/platforms/android-34
    else
        echo "  ERROR: no se pudo extraer platform-34"
        ls -la
        exit 1
    fi
    echo "  OK: $(ls $ANDROID_HOME/platforms/android-34/api.txt)"
else
    echo ">>> platforms;android-34 ya instalado"
fi

# -------------------------------------------------------
# Build-tools 34.0.0
# -------------------------------------------------------
if [ ! -d $ANDROID_HOME/build-tools/34.0.0 ]; then
    echo ">>> build-tools;34.0.0"
    curl -L -o build-tools.zip \
        "https://dl.google.com/android/repository/build-tools_r34-linux.zip"
    mkdir -p $ANDROID_HOME/build-tools/34.0.0
    unzip -q build-tools.zip -d $ANDROID_HOME/build-tools/34.0.0
    # Los zips de build-tools a veces vienen con un subdirectorio android-*
    cd $ANDROID_HOME/build-tools/34.0.0
    if ls android-* >/dev/null 2>&1; then
        mv android-*/* . 2>/dev/null || true
        rm -rf android-*
    fi
    cd $TMPDIR
    echo "  OK: $(ls $ANDROID_HOME/build-tools/34.0.0/aapt 2>/dev/null || echo 'aapt OK')"
else
    echo ">>> build-tools;34.0.0 ya instalado"
fi

# -------------------------------------------------------
# Platform-tools (adb)
# -------------------------------------------------------
if [ ! -f $ANDROID_HOME/platform-tools/adb ]; then
    echo ">>> platform-tools"
    curl -L -o platform-tools.zip \
        "https://dl.google.com/android/repository/platform-tools_r34.0.5-linux.zip"
    rm -rf platform-tools
    unzip -q platform-tools.zip
    rm -rf $ANDROID_HOME/platform-tools
    mv platform-tools $ANDROID_HOME/
    echo "  OK: $(ls $ANDROID_HOME/platform-tools/adb)"
else
    echo ">>> platform-tools ya instalado"
fi

# -------------------------------------------------------
# Limpieza
# -------------------------------------------------------
rm -f $TMPDIR/platform-34.zip $TMPDIR/build-tools.zip $TMPDIR/platform-tools.zip

echo ""
echo "=== Verificación ==="
echo "  platforms/android-34:  $(ls $ANDROID_HOME/platforms/android-34/api.txt 2>/dev/null && echo 'OK' || echo 'FALTA')"
echo "  build-tools/34.0.0:    $(ls $ANDROID_HOME/build-tools/34.0.0/aapt2 2>/dev/null && echo 'OK' || echo 'FALTA')"
echo "  platform-tools/adb:    $(ls $ANDROID_HOME/platform-tools/adb 2>/dev/null && echo 'OK' || echo 'FALTA')"

if [ -f $ANDROID_HOME/platforms/android-34/api.txt ] && \
   [ -f $ANDROID_HOME/build-tools/34.0.0/aapt2 ]; then
    echo ""
    echo "TODO OK — Compilando..."
    cd /home/fabian/git/webtv/webtv-panel
    ./gradlew assembleDebug
fi
