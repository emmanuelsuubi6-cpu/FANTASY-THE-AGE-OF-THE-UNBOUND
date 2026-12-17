# ELYNDRA: The Age of Eternity

**A living fantasy universe. A playable frontier. A world designed around the life you choose.**

ELYNDRA is an ambitious fantasy action RPG and life-simulation project. Its long-term vision spans seven kingdoms, a branching mythic narrative, professions, family dynasties, property and settlement building, trade, politics, with a complete offline single-player campaign.

Current native build: **0.6.7**. This repository contains the **First Frontier playable vertical slice**: a native 3D Godot chapter and a self-contained browser prologue. It is a real, playable foundation for the larger design, not a claim that the full seven-kingdom game is already complete.

## Visual fidelity upgrade

The native First Frontier generates deterministic 512×512 PBR albedo, normal, and roughness maps for its core surfaces, with additional architectural framing, layered forest silhouettes, and modular character gear. See Docs/VISUAL_FIDELITY_UPGRADE.md for the scope, implementation details, performance considerations, and remaining production-art requirements.

## Play the current slice

### Native 3D build
- Godot project: native/AetheriaFrontier/
- Engine baseline: **Godot 4.8 stable**
- Windows x64 preset: **Windows Desktop**
- Android preset: **Android ARM64**
- iOS preset: **iOS** (Xcode project export with complete app-icon set)
- Windows output: dist/windows/ELYNDRA.exe
- Android test package: dist/android/ELYNDRA-Android-arm64.apk
- iOS CI output: dist/ios/ELYNDRA-iOS-XcodeProject.zip

Open native/AetheriaFrontier/project.godot in Godot 4.8 to run or edit the 3D chapter. The scene uses a procedural frontier, dynamic lighting, atmospheric fog, rain, wind and water shaders, physics-based movement, branching dialogue, combat, survival supplies, a multi-phase Vault Warden, and three independent offline save slots with backup recovery.

### Browser prologue
Open web/index.html in a current desktop or mobile browser. The 2D prologue is self-contained and needs no framework or network connection. It includes keyboard and touch input, exploration, combat, story choices, inventory and local browser saves.

## First Frontier chapter

A courier disappears on Aetherion's rain-soaked western march. A signal lens points toward a buried voice beneath Briarwood. The Wayfarer follows the trail through Greyhaven, the forest, Old Watch, the Sundered Shrine and the Sundering Vault.

- Meet Elowen, Mara, Ivo and Soryn. A covenant with Soryn unlocks a solo companion who follows, can be asked to wait or rejoin, and restores vitality during difficult encounters and can revive the player once per in-game day.
- Complete three optional offline side stories: help Mara treat Mossfield's neighbours, rebuild Captain Ivo's Old Watch beacon, and restore Soryn's Rootbound Names archive.
- Explore the optional Whispering Hollow chamber, recover three memory echoes and return to the March with rewards.
- Trade with Mara at Mossfield: buy rations and tonics, or sell gathered Ironwood, Moonleaf and Sunmoss. Purchase and improve a personal Greyhaven homestead, rest safely at home, and track its state on the illustrated atlas. Open the tabbed field guide for quests, inventory/equipment, an illustrated local atlas, lore codex, help and accessibility settings.
- Forge up to three ranks of Marchsteel blade and reinforced travel leathers at Greyhaven; weapon and armor ranks alter combat damage.
- Investigate the broken courier cart and recover the signal lens.
- Choose whether to promise help, warn Greyhaven and make a covenant.
- Gather Moonleaf, Sunmoss and Ironwood along the March, then return to Greyhaven's fieldcraft bench to brew tonics and prepare trail rations.
- Train Fieldcraft through gathering and recipes; rank 3 improves gathering yield and crafted output.
- Fight the Briar Stalker and the Vault Warden.
- Learn the Warden's three-phase resonance pattern and disable its pylons.
- Decide whether the Warden remains free, joins your sigil by consent, or yields its Ember Authority.
- Begin a harder New Age+ cycle after an ending, retaining discipline and forged equipment.
- Continue exploring after the chapter ending; choices persist in local save data.

## Controls

**Windows / gamepad**
| Action | Input |
|---|---|
| Move | WASD or arrow keys |
| Look | Mouse |
| Interact | E |
| Light strike | Space / left mouse |
| Heavy strike | Shift |
| Ember spell | Q |
| Dodge | R |
| Guard | Hold G |
| Ration / water / tonic | F / V / H |
| Quests / field guide | Tab |
| Inventory / pack | I |
| Illustrated atlas | M |
| Lore codex | K |
| Soryn companion stance | C / left shoulder (after making the covenant) |

**Controller:** left stick moves, right stick looks, A interacts, B dodges, X light strike, Y Ember, right shoulder heavy strike, left shoulder commands Soryn, Start opens the field guide and Back closes the active panel.

**Android and iOS**
Landscape touch controls are enabled on touchscreen devices. The left pad moves; the right-side buttons map to Talk, Dodge, Ember, Strike, Heavy and Guard. A compact lower row provides Ration, Water, Tonic, Journal and Soryn's Bond stance.

## Build locally

1. Install Godot **4.8 stable** and matching export templates.
2. Open native/AetheriaFrontier/project.godot.
3. Select **Windows Desktop**, **Android ARM64**, or **iOS** in Project → Export.
4. Set Android SDK and JDK 17 paths in Editor Settings for Android export.
5. For iOS, export on macOS, open the Xcode project and select the real Apple Developer team under Signing & Capabilities.

The GitHub Actions workflow .github/workflows/build-platforms.yml builds Windows x64, an Android ARM64 debug APK, and an iOS Xcode project on pushes to main or feat/**, and on manual dispatch. Download the resulting artifacts from the repository's Actions run:

- elyndra-windows-x64
- elyndra-android-arm64-debug
- elyndra-ios-xcode-project
- elyndra-checksums

The Android APK is a **debug/sideload test build**, not a Play Store-signed release. The Windows executable is unsigned. The iOS artifact is an unsigned Xcode project, not an IPA. Store distribution needs platform signing and device QA.

## Repository map

- native/AetheriaFrontier/ — Godot 4.8 native 3D vertical slice and mobile controls.
- web/index.html — dependency-free browser prologue.
- Docs/MASTER_DESIGN.md — ELYNDRA game design foundation.
- Docs/CONTENT_BIBLE.md — seven kingdoms, factions and first chapter.
- Docs/SYSTEMS_SPEC.md — gameplay and simulation contracts.
- Docs/ROADMAP.md — staged product development.
- Docs/PLATFORM_BUILDS.md — local and CI packaging guidance.
- Source/Aetheria/ and Aetheria.uproject — Unreal Engine C++ starter scaffold reserved for future production-engine evaluation.

## Product truth and scope

The current deliverable is a playable single-player vertical slice. It is not yet the complete seven-kingdom open world, or a commercial release. The full single-player vision still requires the remaining regional worlds, life simulation systems, production character animation and art, voiced narrative, extensive QA, accessibility/localization, platform certification, and release signing. See Known Limitations (Docs/KNOWN_LIMITATIONS.md) and the Production Roadmap (Docs/ROADMAP.md).
