# Known Limitations and Build Status

## Browser prologue

web/index.html is a complete, playable story prologue for the First Frontier. It has hand-authored story scenes, branching choices, continuous exploration, original canvas-rendered scenery and characters, real-time combat, a multi-phase boss encounter, survival resources, a journal, and local browser persistence.

- The world is a handcrafted 2D game scene, not a 3D Unreal environment.
- Story and region simulation are authored for the prologue; a persistent systemic world simulation is not present.
- Save/load is local to one browser profile and device. It does not synchronize across devices or provide account recovery.
- The browser build has not been packaged as a Windows installer, Android APK/AAB, or iOS IPA.

## Unreal production

Aetheria.uproject and Source/Aetheria/ are starter scaffolding. They are not yet an editor-ready, compiled Unreal release. The module needs a verified Unreal Engine/toolchain version, gameplay implementation, assets, maps, input and UI integration, and target-device performance work.

Unreal platform builds require the relevant Unreal toolchain and SDKs. iOS distribution additionally requires macOS, Xcode, signing credentials, and device testing. No Unreal executable, APK, AAB, or IPA is included here.

## Godot Windows vertical slice

native/AetheriaFrontier/ contains a separate Godot 4.8 3D adaptation of the First Frontier. A local Windows x86_64 export is available at dist/windows/Aetheria.exe; its PCK is embedded in the executable. The scene uses procedural geometry, custom wind and water shaders, Forward+ lighting and shadows, fog, rain, a generated ambient drone, physics-based movement, combat, branching story choices, autosave, and a multi-phase Vault Warden.

- This is a focused vertical slice, not the seven-continent open-world game.
- Environment and characters use procedural meshes; production character art, animation, voice acting, and a full audio score are not present.
- NPC routines, factions, economy, settlements, broad spell construction, multiplayer, controller remapping, and localization remain future work.
- The Windows binary is unsigned. It has not had clean-machine, performance, accessibility, or hardware QA.
- The native chapter is an additional Godot build. The Unreal project remains starter scaffolding and is not the engine used for this executable.

## Remaining full-game scope

Seven continents, systemic faction and economy simulation, NPC schedules, the full bestiary and Seven Sin Sovereigns, companions, settlements, broad modular spell authoring, accessibility/localization, production art/animation/audio, native packaging, and platform QA remain future production work.

Do not describe this repository as a finished commercial open-world RPG or a platform-ready release.

