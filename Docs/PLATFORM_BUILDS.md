# Platform Build and Release Guide

## Current status
The browser prologue runs locally. A local, unsigned Windows x86_64 executable for the Godot 4.8 3D First Frontier slice is available at dist/windows/Aetheria.exe; its game data is embedded. The Unreal project remains starter scaffolding. Android and iOS packages are not included. A public release still requires signing and clean-device QA.

## Godot Windows vertical slice
The separate native game source is native/AetheriaFrontier/. It was exported with Godot 4.8 and the official Windows export template.

1. Open native/AetheriaFrontier/project.godot with Godot 4.8.
2. Run the main scene or choose the Windows Desktop preset.
3. Export to dist/windows/Aetheria.exe. The preset embeds the project data in the executable.

The slice targets Windows x86_64 and Forward+ rendering. It uses procedural geometry rather than production art assets. The executable is unsigned and has not been tested on a clean Windows device.

## Unreal Engine setup
1. Install a supported UE5 release and matching Visual Studio toolchain.
2. Create a C++ Games project named Aetheria using the Third Person template.
3. Copy Source/Aetheria into the generated project and align module version in the project descriptor.
4. Add the module to the .uproject descriptor and regenerate project files.
5. Compile Development Editor, resolve engine-version API differences and open the editor.
6. Build the greybox First Frontier map, configure Enhanced Input, GameMode, PlayerController, HUD and data assets.
7. Run automation tests and package Development builds before Shipping.

## Windows
Install Visual Studio with Desktop development with C++, Windows SDK and UE prerequisites. Package Win64 Development, test on a clean Windows machine, then produce Shipping. Sign installer/executable if distributing broadly.

## Android
Install Android Studio and the SDK/NDK/JDK versions supported by the chosen UE5 release. Configure SDK paths, application ID, version, orientation, texture formats and device profiles. Configure a release keystore securely; never commit it. Package arm64 APK for sideload testing and AAB for Play distribution where supported. Test touch controls, memory, thermals, suspend/resume and multiple GPU tiers.

## iOS
Requires macOS, compatible Xcode, Apple Developer signing identity and provisioning profile. Set bundle identifier, signing, minimum OS, icons, launch assets and privacy declarations. Package and test on physical devices through Xcode/TestFlight. A Windows-only host cannot produce the final signed iOS package.

## Browser
Open web/index.html. This is a convenience prototype, not a native package.

## Release gates
No critical crash or save-corruption defects; performance and memory budgets met on minimum devices; controller, keyboard/mouse and touch verified; accessibility/localization complete; privacy, age rating, store metadata, legal review and signing complete.


