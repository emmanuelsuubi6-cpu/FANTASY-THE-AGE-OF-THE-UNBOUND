# Known Limitations and Build Status

## Browser prologue

web/index.html is a complete, playable story prologue for the First Frontier. It has hand-authored story scenes, branching choices, continuous exploration, original canvas-rendered scenery and characters, real-time combat, a multi-phase boss encounter, survival resources, a journal, and local browser persistence.

- The world is a handcrafted 2D game scene, not a 3D Unreal environment.
- Story and region simulation are authored for the prologue; a persistent systemic world simulation is not present.
- Save/load is local to one browser profile and device. It does not synchronize across devices or provide account recovery.
- The browser build has not been packaged as a Windows installer, Android APK/AAB, or iOS IPA.

## Unreal production

Aetheria.uproject and Source/Aetheria/ are starter scaffolding. They are not yet an editor-ready, compiled Unreal release. The module needs a verified Unreal Engine/toolchain version, gameplay implementation, assets, maps, input and UI integration, and target-device performance work.

Native platform builds require the relevant Unreal toolchain and SDKs. iOS distribution additionally requires macOS, Xcode, signing credentials, and device testing. No executable, installer, APK, AAB, or IPA is included here.

## Remaining full-game scope

Seven continents, systemic faction and economy simulation, NPC schedules, the full bestiary and Seven Sin Sovereigns, companions, settlements, broad modular spell authoring, accessibility/localization, production art/animation/audio, native packaging, and platform QA remain future production work.

Do not describe this repository as a finished commercial open-world RPG or a platform-ready release.
