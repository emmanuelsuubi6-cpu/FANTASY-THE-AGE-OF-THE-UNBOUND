# ELYNDRA — Platform Build and Release Guide

## Build targets

- **Windows x64:** Godot 4.8 stable, Windows Desktop export, unsigned executable with embedded game data.
- **Android ARM64:** Godot 4.8 stable, debug APK for sideload testing, landscape orientation and on-screen controls.
- **iOS ARM64:** Godot 4.8 stable, exported Xcode project. Mobile builds use a lighter render tier. The CI artifact is unsigned and project-only; an Apple Developer team, signing identity and provisioning are required to create a device-installable IPA or App Store archive.
- **Browser:** standalone HTML prologue.
- **Unreal:** C++ starter scaffold retained for engine evaluation; it is not the current executable target.

## Windows build

1. Install Godot 4.8 stable and matching export templates.
2. Open the native/AetheriaFrontier/project.godot project.
3. Choose Project → Export → Windows Desktop.
4. Export to dist/windows/ELYNDRA.exe.

The preset embeds project data in the executable. It is unsigned. Public distribution requires trusted code signing and clean-machine testing.

## Android build

Godot's Android export requires matching export templates, OpenJDK 17 and Android SDK components. The CI workflow pins SDK platform 36, build-tools 36.1.0, NDK 29.0.14206865 and CMake 3.22.1.

1. Install OpenJDK 17.
2. Install Android SDK platform-tools, platforms;android-36, build-tools 36.1.0, NDK 29.0.14206865 and CMake 3.22.1.
3. In Godot Editor Settings → Export → Android, set Java SDK and Android SDK paths.
4. Choose Android ARM64, then export to dist/android/ELYNDRA-Android-arm64.apk.
5. Install a test package with adb install -r dist/android/ELYNDRA-Android-arm64.apk.

The preset targets arm64-v8a. CI creates a temporary debug key; its APK is for sideload testing, not Play Store release. Never commit a release keystore or passwords.

## iOS build

Godot iOS exports require macOS with Xcode and matching Godot export templates. The CI export job uses GitHub's macos-15 runner and explicitly selects its installed Xcode 26.3 toolchain, avoiding the older default Xcode 16.4 SDK that cannot link the Godot 4.8 iOS template libraries. The checked-in preset is named iOS and targets ARM64 devices with bundle identifier com.elyndra.ageofeternity.

1. Install Godot 4.8 stable and matching export templates on macOS.
2. Open native/AetheriaFrontier/project.godot.
3. Choose Project → Export → iOS and export the Xcode project.
4. Open the generated .xcodeproj in Xcode.
5. In Signing & Capabilities, select the Apple Developer team, confirm the bundle ID is registered to that team, and resolve provisioning.
6. Build to a connected device or archive for distribution.

The GitHub workflow uses macOS 15 with Xcode 26.3 selected for iOS export and Xcode validation, then uploads elyndra-ios-xcode-project, an Xcode project ZIP. Its preset uses 0000000000 as a generation placeholder when no APPLE_TEAM_ID repository secret is configured. Add the 10-character Apple Team ID as the APPLE_TEAM_ID Actions secret to bake the correct team into future exports. This is not a signing certificate or provisioning profile. The workflow validates the generated project with `xcodebuild -list` and performs an unsigned ARM64 iOS device-target compile using `xcodebuild ... CODE_SIGNING_ALLOWED=NO build`. It deliberately exports the Xcode project only, not an IPA; no Apple credentials are stored in the repository. Android and iOS share the mobile render tier with reduced texture dimensions, terrain density, foliage, rain, shadow distance and volumetric fog.

## Automated GitHub builds

Workflow: .github/workflows/build-platforms.yml.

It runs on pushes to main or feat/** and manual dispatch. It installs Godot 4.8 and the required platform toolchains, boots the native scene headlessly, and exports available targets:

- elyndra-windows-x64: ELYNDRA.exe plus a convenience ZIP.
- elyndra-android-arm64-debug: installable debug/sideload APK.
- elyndra-ios-xcode-project: Xcode project ZIP for signing and device deployment in Xcode.
- elyndra-checksums: SHA-256 checksums for Windows and Android binaries.

Open the repository Actions tab, select Build ELYNDRA platform artifacts, open the latest successful run and download the artifacts. GitHub artifact retention is 30 days.

## Release signing

Never commit production keystores, Apple certificates, provisioning profiles or passwords. Configure protected secrets before producing public Android or Apple packages. Maintain the stable Android application ID (com.elyndra.ageofeternity) and iOS bundle identifier (com.elyndra.ageofeternity), increment app version codes for every published update and protect signing keys with offline backups. The CI Android debug key is not suitable for store publication.

## Release gates

Clean-device install/launch; saves and update migration; controls and suspend/resume; low-end memory/thermal testing; accessibility and localization; privacy, age rating, legal review, storefront metadata and support; signed public binaries and checksums.

The 0.6.0 build includes the Whispering Hollow optional dungeon, tabbed field guide, three local save slots, persistent gameplay/accessibility settings, and up to three ranks of forgeable weapons and armor. Windows product/file version and Android/iOS application versions are incremented to 0.6.0 (Android version code 5).
