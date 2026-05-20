# WebTV Panel

Aplicación Android para control remoto de WebTV.

## Requisitos

- Android Studio Hedgehog (2023.1.1) o superior
- JDK 17
- Android SDK 34
- Gradle 8.2+

## Compilación

```bash
cd webtv-panel
./gradlew assembleDebug
```

APK generado en `webtv-panel/app/build/outputs/apk/debug/`.

## Instalación

```bash
./gradlew installDebug
# o instala manualmente el APK en el dispositivo
```

## Estructura

```
webtv-panel/
├── app/              # Módulo principal
├── build.gradle.kts  # Configuración de build
└── settings.gradle.kts
```

## Licencia

MIT
