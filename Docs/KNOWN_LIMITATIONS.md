# Known Limitations and Build Status

## Implemented in the repository

- Self-contained browser 2D First Frontier prologue with authored scenes, exploration, combat, choices and local browser saves.
- Godot 4.8 native 3D First Frontier chapter with procedural terrain/architecture, dynamic lighting, rain, fog, wind/water shaders, physics movement, dialogue, combat, survival resources, boss phases, branching outcomes and local autosave.
- Android on-screen controls injected into Godot's input pipeline.
- A saved Fieldcraft loop: gather Moonleaf, Sunmoss and Ironwood, craft tonics and rations at Greyhaven, and advance profession rank.
- Windows Desktop, Android ARM64 and iOS ARM64 export presets.
- GitHub Actions workflows configured for Windows x64 executable, Android ARM64 debug APK, and iOS Xcode-project exports.

## Not implemented

This repository is not a finished commercial AAA open-world RPG or MMORPG. It does not yet contain all seven kingdoms, a persistent shared world, production NPC autonomy, multiplayer, a complete city/kingdom simulator, deep family/dynasty gameplay, production character models/animation, voice acting or a complete original score.

The native chapter is a focused single-player vertical slice using procedural meshes. It has not received production art/animation, broad accessibility/localization or formal hardware QA.

## Platform status

- Windows output is configured as an unsigned executable; clean-machine compatibility and performance QA remain required.
- Android export targets arm64-v8a. CI produces a debug/sideload APK, not a release-signed Play Store package. Physical-device install, GPU compatibility, thermal and suspend/resume tests remain release gates.
- iOS CI produces an unsigned Xcode project ZIP. A device-installable IPA or App Store archive requires the owner's Apple Developer team, signing certificate and provisioning profile, plus Xcode signing and device testing.
- The existing browser game stores saves locally to its browser profile.
- Unreal project files are starter scaffolding only and are not compiled into the current native build.

## Live operations

No multiplayer service, account system, live economy, moderation operation, payment service or server-authoritative world simulation is running. The system specification describes future requirements, not implemented features.

## Production dependencies

A commercial release still requires production engineering, art, animation, audio, narrative, QA, optimization, localization, legal/IP review, platform certification, distribution signing and customer support. Do not describe the product as fully shipped until those gates pass.
