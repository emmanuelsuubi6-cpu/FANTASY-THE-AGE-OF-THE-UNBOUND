# ELYNDRA — Production Roadmap
**Baseline: December 2026**

## Delivered repository foundation
- [x] Core vision, seven-kingdom setting, content bible and systems contracts.
- [x] Browser-based 2D First Frontier prologue with local saves and keyboard/touch input.
- [x] Godot 4.8 native 3D First Frontier chapter with exploration, dialogue, combat, survival, a multi-phase boss and branching finale.
- [x] Windows x64 export preset.
- [x] Android ARM64 export preset and on-screen touch input layer.
- [x] iOS ARM64 Xcode-project export preset and macOS CI pipeline.
- [x] Automated Windows x64 and Android ARM64 build, headless native boot and browser syntax validation.
- [ ] Complete clean-device QA and Apple signing/provisioning for iOS distribution.

## Milestone 1 — First Frontier release candidate
Validate Windows on clean Windows 10/11 machines; install and smoke-test Android ARM64 on low-, mid- and high-tier devices; sign and deploy the iOS Xcode project through an Apple Developer team; verify save recovery, suspend/resume, touch controls, thermals and memory; add controller remapping, accessibility settings, options and privacy-conscious crash reporting.

**Acceptance:** no critical crash or save-loss defect in the declared test matrix; artifacts reproducible from tagged source.

## Milestone 2 — Vertical slice expansion
Add one complete profession path, a workshop and regional trade loop; NPC schedules, needs, relationships and witnessed-event memory; a companion arc and second dungeon; a home parcel with furnishing, storage and construction; save migration, backup/restore and automated gameplay tests.

**Acceptance:** adventure, profession and home loops each have a short playable arc with visible consequences.

## Milestone 3 — Aetherion regional sandbox
Expand Greyhaven with districts, services, citizens and local politics. Add village growth, property, contracts, crafting quality, transport, supply chains, faction influence, law, governance, settlement events, family foundations and bounded inheritance.

**Acceptance:** the player can complete the regional story or ignore it and still maintain a coherent profession and life loop.

## Milestone 4 — Seven-kingdom campaign
Build distinct capital and frontier regions for Sylvaris, Drakmor, Qasyr, Vinterra, Thalassia and Noctyra. Add cultural histories, traversal, regional economies, complete Fracturing of Eternity narrative, multiple claimants and endings, creature ecology, dungeons, factions and companions.

**Acceptance:** each kingdom has a recognizable gameplay identity, not merely a different art set.

## Milestone 5 — Persistent world and MMORPG feasibility
Prototype server-authoritative co-op, then limited shared-world zones. Build identity, persistence, authority, abuse reporting, moderation, anti-cheat and operations tooling. Validate economy integrity, home privacy, instance rules, rollback recovery, population density and simulation LOD.

**Acceptance:** shared-world play is secure and stable without undermining solo play or allowing permanent territory lockout.

## Milestone 6 — Commercial production
Production art/animation, voice acting, original music, cinematic direction, localization, accessibility certification, platform certification, legal review, customer support and release operations.

## Explicit current-build boundary
The current vertical slice is not a finished AAA MMORPG, does not contain all seven kingdoms, and does not implement the complete family, empire, economy or NPC simulation systems. Those are production milestones, not hidden features.


## Fieldcraft prototype added to First Frontier

The Western March now contains seven harvestable resource nodes (Moonleaf, Sunmoss and Ironwood) plus a Greyhaven workbench. Gathering and recipes award Fieldcraft experience; rank 3 improves yields. Crafted tonics, rations and depleted nodes persist after loading. This is an early playable profession loop, not the complete multi-profession and regional-market simulation.
