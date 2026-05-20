#!/usr/bin/env bash
set -euo pipefail

ANDROID_HOME=/usr/lib/android-sdk
PROJECT_DIR=/home/fabian/git/webtv/webtv-panel

echo "=== Instalando dependencias ==="
sudo apt install -y openjdk-17-jdk wget unzip
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
export PATH=$JAVA_HOME/bin:$PATH
echo "JAVA_HOME=$JAVA_HOME"

echo "=== Preparando SDK ==="
sudo chown -R $USER:$USER $ANDROID_HOME 2>/dev/null || true
mkdir -p $ANDROID_HOME/{platforms,build-tools,platform-tools,cmdline-tools}

cd /tmp

echo "=== Instalando cmdline-tools ==="
if [ ! -f $ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager ]; then
    wget -q --show-progress https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip
    rm -rf cmdline-tools
    unzip -q commandlinetools-linux-11076708_latest.zip
    mkdir -p $ANDROID_HOME/cmdline-tools/latest
    mv cmdline-tools/* $ANDROID_HOME/cmdline-tools/latest/
    rm commandlinetools-linux-11076708_latest.zip
fi
export PATH=$ANDROID_HOME/cmdline-tools/latest/bin:$PATH

echo "=== Instalando platforms android-34 ==="
if [ ! -d $ANDROID_HOME/platforms/android-34 ]; then
    wget -q --show-progress https://dl.google.com/android/repository/platform-34_r02.zip
    unzip -q platform-34_r02.zip
    # el zip extrae un directorio platform-34
    mv platform-34 $ANDROID_HOME/platforms/android-34
    rm platform-34_r02.zip
fi

echo "=== Instalando build-tools 34.0.0 ==="
if [ ! -d $ANDROID_HOME/build-tools/34.0.0 ]; then
    wget -q --show-progress https://dl.google.com/android/repository/build-tools_r34.0.0-linux.zip
    mkdir -p $ANDROID_HOME/build-tools/34.0.0
    unzip -q build-tools_r34.0.0-linux.zip -d $ANDROID_HOME/build-tools/34.0.0
    rm build-tools_r34.0.0-linux.zip
fi

echo "=== Instalando platform-tools ==="
if [ ! -d $ANDROID_HOME/platform-tools ]; then
    wget -q --show-progress https://dl.google.com/android/repository/platform-tools_r34.0.5-linux.zip
    unzip -q platform-tools_r34.0.5-linux.zip
    mv platform-tools $ANDROID_HOME/
    rm platform-tools_r34.0.5-linux.zip
fi

echo "=== Verificando ==="
ls $ANDROID_HOME/platforms/android-34/
ls $ANDROID_HOME/build-tools/34.0.0/
ls $ANDROID_HOME/platform-tools/ 2>/dev/null

echo "=== Compilando proyecto ==="
cd "$PROJECT_DIR"
chmod +x gradlew
ANDROID_HOME=$ANDROID_HOME JAVA_HOME=$JAVA_HOME ./gradlew assembleDebug || {
    echo "=== Gradle falló. Probando con ANDROID_HOME explícito ==="
    echo "sdk.dir=$ANDROID_HOME" > local.properties
    ANDROID_HOME=$ANDROID_HOME JAVA_HOME=$JAVA_HOME ./gradlew assembleDebug
}

echo ""
echo "=== APK generado ==="
ls -lh app/build/outputs/apk/debug/*.apk 2>/dev/null || echo "No se encontró APK"
