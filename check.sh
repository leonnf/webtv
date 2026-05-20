#!/usr/bin/env bash
set -euo pipefail

ANDROID_HOME=/usr/lib/android-sdk
PROJECT_DIR=/home/fabian/git/webtv/webtv-panel
PASS=0
FAIL=0

check() {
    local desc=$1
    shift
    if eval "$@" &>/dev/null; then
        echo "  ✅ $desc"
        PASS=$((PASS+1))
    else
        echo "  ❌ $desc"
        FAIL=$((FAIL+1))
    fi
}

echo "=== Verificación del entorno ==="

JAVA_VER=$(java -version 2>&1 | head -1)
echo "  Java: $JAVA_VER"

check "ANDROID_HOME existe" "[ -d '$ANDROID_HOME' ]"
check "ANDROID_HOME no vacío" "ls -A '$ANDROID_HOME' | head -1"
check "platforms/android-34/" "[ -d '$ANDROID_HOME/platforms/android-34' ]"
check "android-34/api.txt existe" "[ -f '$ANDROID_HOME/platforms/android-34/api.txt' ]"
check "android-34/data/res/values" "[ -d '$ANDROID_HOME/platforms/android-34/data/res/values' ]"
check "build-tools/34.0.0/" "[ -d '$ANDROID_HOME/build-tools/34.0.0' ]"
check "build-tools aapt" "[ -f '$ANDROID_HOME/build-tools/34.0.0/aapt2' ]" 2>/dev/null
check "build-tools d8" "[ -f '$ANDROID_HOME/build-tools/34.0.0/d8' ]" 2>/dev/null
check "build-tools apksigner" "[ -f '$ANDROID_HOME/build-tools/34.0.0/apksigner' ]" 2>/dev/null
check "platform-tools/adb" "[ -f '$ANDROID_HOME/platform-tools/adb' ]" 2>/dev/null

echo ""
echo "=== Proyecto ==="
cd "$PROJECT_DIR"
check "settings.gradle.kts" "[ -f settings.gradle.kts ]"
check "build.gradle.kts (root)" "[ -f build.gradle.kts ]"
check "app/build.gradle.kts" "[ -f app/build.gradle.kts ]"
check "MainActivity.kt" "[ -f app/src/main/java/com/webtv/panel/MainActivity.kt ]"
check "AndroidManifest.xml" "[ -f app/src/main/AndroidManifest.xml ]"
check "gradlew" "[ -f gradlew ]"
check "gradlew ejecutable" "[ -x gradlew ]"
check "gradle-wrapper.jar" "[ -f gradle/wrapper/gradle-wrapper.jar ]"
check "gradle-wrapper.properties" "[ -f gradle/wrapper/gradle-wrapper.properties ]"

echo ""
echo "=== Resumen: $PASS ok, $FAIL fallos ==="

if [ $FAIL -eq 0 ]; then
    echo "TODO OK — podés compilar con: cd $PROJECT_DIR && ./gradlew assembleDebug"
else
    echo "Faltan componentes. Corregí los ❌ y reintentá."
fi
