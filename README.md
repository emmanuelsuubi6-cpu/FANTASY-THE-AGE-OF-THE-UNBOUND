# Fantasy: The Age of the Unbound

## The First Frontier

The first chapter of Aetheria's Age of Unbinding follows a missing courier and a child's voice coming from a buried beacon. The Western March spans Greyhaven, Mossfield, Briarwood, Old Watch, the Sundered Shrine, and the Sundering Vault. Its final question is whether the ancient keeper is a monster, a prisoner, or the only thing still holding the world closed.

### Windows 3D build

The native Godot 4.8 project is in native/AetheriaFrontier/. The Windows release output is dist/windows/Aetheria.exe in the local build workspace; the game data is embedded in the executable. It uses Godot's Forward+ renderer, dynamic shadows, atmospheric fog and rain, custom wind and water shaders, physics-based movement, a branching story, combat, survival supplies, a three-phase boss, and local save data.

Open native/AetheriaFrontier/project.godot with Godot 4.8 to edit or run the scene. Its Windows Desktop export preset writes dist/windows/Aetheria.exe.

### Browser prologue

Open web/index.html in a current desktop or mobile browser. It is a dependency-free 2D version of the same story and requires no build step or network connection. Browser saves stay in that browser profile.

### What you can play

- Explore the rain-soaked frontier and meet Elowen, Mara, Ivo, and Soryn.
- Follow the signal lens from the broken cart to Old Watch and the shrine.
- Choose whether to promise help, warn Greyhaven, and make a covenant with Soryn.
- Fight the Briar Stalker and Vault Warden, manage stamina and Ember magic, dodge or guard, and disable three resonance pylons.
- Decide whether the Warden stays free, enters your sigil by consent, or yields its Ember Authority.
- Open the field journal with Tab. The Windows build saves automatically in the player's Godot user-data folder.

### Windows controls

| Action | Keyboard / mouse |
|---|---|
| Move | WASD or arrow keys |
| Look | Mouse |
| Interact / speak | E |
| Quick strike | Space or left click |
| Heavy strike | Shift |
| Ember lance | Q |
| Dodge | R |
| Guard | Hold G |
| Eat a trail ration | F |
| Drink rainwater | V |
| Use a field tonic | H |
| Journal | Tab |

### Project contents

- native/AetheriaFrontier/ — Godot 4.8 3D Windows game source.
- web/index.html — dependency-free browser prologue.
- Docs/FIRST_FRONTIER_SLICE.md — story and systems in this chapter.
- Docs/MASTER_DESIGN.md, Docs/SYSTEMS_SPEC.md, and Docs/CONTENT_BIBLE.md — the wider world and production design.
- Source/Aetheria/ and Aetheria.uproject — Unreal Engine starter scaffolding for the longer-term production target.

### Scope

This is a playable story vertical slice, not a finished commercial AAA open-world game. It does not contain the seven-continent world, full faction simulation, production character animation, broad spell construction, multiplayer, or platform QA. The current Windows build is unsigned and has not been validated on a clean Windows machine. Android and iOS packages are not included. See Docs/KNOWN_LIMITATIONS.md and Docs/PLATFORM_BUILDS.md.

