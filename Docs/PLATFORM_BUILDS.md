# ELYNDRA — Platform Build and Release Guide

## Build targets
- **Windows x64:** Godot 4.8 stable, Windows Desktop export, unsigned executable with embedded game data.
- **Android ARM64:** Godot 4.8 stable, Android debug APK for sideload testing, landscape orientation and on-screen controls.
- **Browser:** standalone HTML prologue.
- **Unreal:** C++ starter scaffold retained for engine evaluation; it is not the current executable target.

## Windows build
1. Install Godot 4.8 stable and matching export templates.
2. Open `native/AetheriaFrontier/project.godot`.
3. Choose Project → Export → Windows Desktop.
4. Export to `dist/windows/ELYNDRA.exe`.

The preset embeds project data in the executable. It is unsigned. Public distribution requires trusted code signing and clean-machine testing.

## Android build
Godot's Android export requires matching export templates, OpenJDK 17 and Android SDK components. The CI workflow pins SDK platform 36, build-tools 36.1.0, NDK 29.0.14206865 and CMake 3.22.1.

1. Install OpenJDK 17.
2. Install Android SDK platform-tools, platforms;android-36, build-tools;36.1.0, ndk;29.0.14206865 and cmake;3.22.1.
3. In Godot Editor Settings → Export → Android, set Java SDK and Android SDK paths.
4. Choose **Android ARM64**, then export to `dist/android/ELYNDRA-Android-arm64.apk`.
5. Install a test package with `adb install -r dist/android/ELYNDRA-Android-arm64.apk`.

The preset targets arm64-v8a. CI creates a temporary debug key; its APK is for sideload testing, not Play Store release. Never commit a release keystore or passwords.

## Automated GitHub builds
Workflow: `.github/workflows/build-platforms.yml`.

It runs on pushes to `main` or `feat/**` and manual dispatch. It installs Godot 4.8 and export templates, configures Android build dependencies, exports both targets and uploads:
- `elyndra-windows-x64`: `ELYNDRA.exe` plus a convenience ZIP.
- `elyndra-android-arm64-debug`: installable test APK.
- `elyndra-checksums`: SHA-256 checksums.

Open the repository Actions tab, select **Build ELYNDRA platform artifacts**, open the latest successful run and download the artifacts. GitHub artifact retention is 30 days.

## Release signing
Never commit a production keystore or password. Configure a protected keystore and signing secrets before producing public Android APK/AAB packages. Maintain a stable application ID (`com.elyndra.ageofeternity`), increment version code for every published update and protect signing keys with offline backups. The CI debug key is not suitable for store publication.

## Release gates
Clean-device install/launch; saves and update migration; controls and suspend/resume; low-end memory/thermal testing; accessibility and localization; privacy, age rating, legal review, storefront metadata and support; signed public binaries and checksums.
