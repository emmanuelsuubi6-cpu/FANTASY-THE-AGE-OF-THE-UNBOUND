# Known Limitations and Build Status

## Implemented in the repository

- Self-contained browser 2D First Frontier prologue with authored scenes, exploration, combat, choices and local browser saves.
- Godot 4.8 native 3D First Frontier chapter with procedural terrain/architecture, dynamic lighting, rain, fog, wind/water shaders, physics movement, dialogue, combat, survival resources, boss phases, branching outcomes and local autosave.
- Android/iOS touch controls and standard gamepad movement, look, combat, interaction and menu mappings.
- Tabbed field guide with quest journal, equipment pack, illustrated local atlas, lore codex, help and accessibility settings.
- Three optional side stories, the Whispering Hollow optional dungeon, New Age+ replay, the purchasable/upgradable Wayfarer Homestead and Mara's local materials market.
- Three independent offline save slots, per-slot backup recovery, manual/periodic autosave and file-based journey backup export/import.
- Greyhaven weapon/armor forging with combat-stat progression; Soryn follow/wait, healing and once-per-day revive.
- A saved Fieldcraft loop: gather Moonleaf, Sunmoss and Ironwood, craft tonics and rations at Greyhaven, and advance profession rank.
- Windows Desktop, Android ARM64 and iOS ARM64 export presets.
- GitHub Actions workflows configured for Windows x64 executable, Android ARM64 debug APK, and iOS Xcode-project exports. Windows and Android 0.6.6 exports have passed the current headless integration suite; the 0.6.6 iOS Xcode export is queued for a macOS runner.

## Not implemented

This repository is not yet the finished commercial single-player open-world RPG and life simulator. It does not yet contain all seven kingdoms, production NPC autonomy, a complete city/kingdom simulator, deep family/dynasty gameplay, production character models/animation, voice acting or a complete original score.

The native chapter is a focused single-player vertical slice using procedural meshes. It has not received production art/animation, broad accessibility/localization or formal hardware QA.

## Platform status

- Windows output is configured as an unsigned executable; clean-machine compatibility and performance QA remain required.
- Android export targets arm64-v8a. CI produces a debug/sideload APK, not a release-signed Play Store package. Physical-device install, GPU compatibility, thermal and suspend/resume tests remain release gates.
- iOS CI produces an unsigned Xcode project ZIP. A device-installable IPA or App Store archive requires the owner's Apple Developer team, signing certificate and provisioning profile, plus Xcode signing and device testing.
- The existing browser game stores saves locally to its browser profile.
- Unreal project files are starter scaffolding only and are not compiled into the current native build.

## Live operations

The game is designed to run offline as a self-contained single-player product. No multiplayer service, account system, live economy, moderation operation or payment service is planned or required.

## Production dependencies

A commercial release still requires production engineering, art, animation, audio, narrative, QA, optimization, localization, legal/IP review, platform certification, distribution signing and customer support. Do not describe the product as fully shipped until those gates pass.
