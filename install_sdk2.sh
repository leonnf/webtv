#!/usr/bin/env bash
set -euo pipefail

ANDROID_HOME=/usr/lib/android-sdk
JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
export JAVA_HOME
export PATH=$JAVA_HOME/bin:$PATH

echo "=== Registrando SDK en local.properties ==="
cd /home/fabian/git/webtv/webtv-panel
echo "sdk.dir=$ANDROID_HOME" > local.properties

echo "=== Preparando sdkmanager ==="
# Fix: create the internal structure sdkmanager espera
mkdir -p $ANDROID_HOME/cmdline-tools/latest/lib
touch $ANDROID_HOME/cmdline-tools/latest/package.xml

export PATH=$ANDROID_HOME/cmdline-tools/latest/bin:$PATH

echo "=== Instalando components ==="
yes | sdkmanager --sdk_root=$ANDROID_HOME \
    "platforms;android-34" \
    "build-tools;34.0.0" \
    "platform-tools" 2>&1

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
