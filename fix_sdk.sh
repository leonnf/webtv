#!/usr/bin/env bash
set -euo pipefail

ANDROID_HOME=/usr/lib/android-sdk

cd /tmp

install_platform() {
    echo "=== Platforms android-34 ==="
    rm -f platform-34_r02.zip 2>/dev/null
    wget -q --show-progress https://dl.google.com/android/repository/platform-34_r02.zip
    rm -rf platform-34 2>/dev/null
    unzip -q platform-34_r02.zip
    mkdir -p $ANDROID_HOME/platforms
    rm -rf $ANDROID_HOME/platforms/android-34
    # el zip extrae a platform-34/ o android-34/
    if [ -d platform-34 ]; then
        mv platform-34 $ANDROID_HOME/platforms/android-34
    elif [ -d android-34 ]; then
        mv android-34 $ANDROID_HOME/platforms/android-34
    else
        echo "  ❌ No se encontró el directorio extraído. Contenido:"
        ls -la
        exit 1
    fi
    rm platform-34_r02.zip
    echo "  ✅ $(ls $ANDROID_HOME/platforms/android-34/api.txt 2>/dev/null && echo 'OK' || echo 'FALLÓ')"
}

install_buildtools() {
    echo "=== Build-tools 34.0.0 ==="
    rm -f build-tools_r34-linux.zip 2>/dev/null
    wget -q --show-progress https://dl.google.com/android/repository/build-tools_r34-linux.zip
    rm -rf $ANDROID_HOME/build-tools/34.0.0
    mkdir -p $ANDROID_HOME/build-tools/34.0.0
    unzip -q build-tools_r34-linux.zip -d $ANDROID_HOME/build-tools/34.0.0
    # el zip extrae a android-*/, mover contenido al raíz
    if ls $ANDROID_HOME/build-tools/34.0.0/android-* >/dev/null 2>&1; then
        cd $ANDROID_HOME/build-tools/34.0.0
        mv android-*/* .
        rm -rf android-*
        cd /tmp
    fi
    rm -f build-tools_r34-linux.zip
    echo "  ✅ $(ls $ANDROID_HOME/build-tools/34.0.0/aapt 2>/dev/null && echo 'OK' || echo 'FALLÓ')"
}

install_platform
install_buildtools

echo ""
echo "=== Compilando ==="
cd /home/fabian/git/webtv/webtv-panel
./gradlew assembleDebug
