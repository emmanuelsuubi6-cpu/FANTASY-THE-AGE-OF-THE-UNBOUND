# ELYNDRA — Single-Player Production Roadmap
**Baseline: December 2026**

## Product direction
ELYNDRA is now exclusively a single-player, offline-first fantasy action RPG and life simulator. Multiplayer, MMORPG services, online economies, accounts, moderation infrastructure and server-authoritative systems are out of scope. Every quest, profession, companion, settlement and endgame activity must be completable alone.

## Delivered foundation
- [x] Seven-kingdom setting, lore, content bible and systems contracts.
- [x] Browser-based 2D First Frontier prologue with local saves.
- [x] Godot 4.8 native 3D First Frontier chapter with exploration, dialogue, combat, survival, boss phases and branching finale.
- [x] Windows x64 and Android ARM64 export presets and automated packaging.
- [x] iOS ARM64 Xcode export preset and macOS pipeline configuration.
- [x] Headless scene boot and gameplay integration tests for gathering, crafting, Fieldcraft, optional quests/dungeon, equipment, homestead, market, companion, settings and save recovery.
- [x] Local single-player save with backup recovery.

## Milestone 1 — First Frontier complete
- Finish the Western March chapter as a self-contained 4–6 hour experience.
- [x] Add Soryn as an offline companion with follow/wait stance, contextual journal state, restorative combat support and a once-per-day lethal-damage revive. Expanded companion dialogue remains planned.
- [x] Add a tabbed field guide with quest journal, inventory/equipment, world atlas, lore codex and control/accessibility reference.
- [x] Add manual local save from the field guide.
- [x] Add camera sensitivity, camera follow distance, ambient sound, field-guide/dialogue text-size and combat-difficulty settings with local persistence.
- [x] Add periodic autosave notifications, per-slot backup recovery and file-based export/import with schema validation. Versioned migration beyond the current backward-compatible defaults remains planned.
- [x] Add a local day-night cycle, campfire rest, restorative recovery and persisted calendar.
- [x] Add Mara's optional single-player quest, persistent completion and local rewards.
- [x] Add Captain Ivo's optional beacon-repair quest with persistent completion and local rewards.
- [x] Add Soryn's optional Rootbound Names story, renewable fieldcraft resources, and local rewards.
- [x] Add at least three optional quests.
- [x] Add the Whispering Hollow optional dungeon branch with three recoverable memory echoes, local rewards and persisted progress.
- Expand post-ending free-roam activities.
- [x] Add gamepad movement, camera look, combat, dodge, interaction, companion and field-guide mappings.
- Add full input remapping, subtitles, graphics presets and broader accessibility options.
- [x] Add three independent offline save slots, manual save, autosave notifications and journey backup export/import.

**Acceptance:** the chapter can be completed offline from a fresh install, with all major branches reachable and saves surviving restart.

## Milestone 2 — Aetherion regional sandbox
- Expand Greyhaven into a multi-district town with schedules, named residents, services and local politics.
- [x] Add a purchasable Greyhaven homestead with a basic shelter, a paid improvement tier, visible porch/fence/lantern upgrades and restorative home rest.
- Add furnishing, storage, repairs and broader property ownership.
- [x] Add three-rank weapon forging and armor reinforcement at the Greyhaven workbench, with material/crown costs and combat-stat effects.
- Add several complete solo professions: fieldcraft, cooking, smithing, tailoring, alchemy, fishing and trade.
- [x] Add Mara's offline local market for buying rations/tonics and selling gathered materials.
- Add regional demand, contracts, caravans, local prices, taxes and supply chains.
- Add relationship arcs, recruitable companions, household routines and bounded NPC memory.

**Acceptance:** the player can live in the region indefinitely through adventure, trade, crafting, relationships and home-building without being forced into the main quest.

## Milestone 3 — Seven-kingdom campaign
- Build handcrafted regions for Sylvaris, Drakmor, Qasyr, Vinterra, Thalassia and Noctyra.
- Give each kingdom a capital, frontier, settlements, dungeons, faction conflicts, traversal identity and regional economy.
- Add the complete Fracturing of Eternity narrative, claimants, companion arcs, political choices and multiple endings.
- Add races, origins, equipment families, magic disciplines, creatures and region-specific professions.
- Build solo party tactics and companion relationship quests.

**Acceptance:** each kingdom offers a complete story arc and meaningful non-combat progression.

## Milestone 4 — Life, family and settlement simulation
- Add consent-led relationships, partnership, marriage, household management, parenting and education.
- Add property parcels, modular construction, furnishing, residents, upkeep and local services.
- Add village growth, civic projects, governance, laws, reputation and succession.
- Add family histories, inheritance, wills, legacy objects and successor play.

**Acceptance:** a player can choose an adventurer, artisan, merchant, scholar, builder, parent or ruler life and maintain a persistent solo world.

## Milestone 5 — Endgame and replayability
- Add high-tier dungeons, mythic hunts, faction resolutions, collection systems and challenge arenas.
- [x] Add New Age+ with carried discipline/gear, returning-player starting crowns and tougher enemy tuning. Full branch-aware world-state carryover remains planned.
- Add post-campaign regional events, companion epilogues and settlement legacy challenges.
- Tune combat, economy, progression, survival and difficulty across the complete campaign.

**Acceptance:** meaningful solo progression remains after the central story concludes, without infinite grind or online events.

## Milestone 6 — Commercial release quality
- Replace procedural placeholder assets with authored, optimized production characters, creatures, environments, animation and VFX.
- Commission original music, ambience, sound effects, voice acting and cinematic direction.
- Complete localization, accessibility, privacy, legal/IP, performance, compatibility and platform certification.
- Complete clean-device QA and sign Windows, Android and iOS releases with the owner's distribution credentials.

**Acceptance:** release candidate meets platform technical requirements, save integrity, performance targets and content-completeness gates.

## Explicit scope boundary
The current repository is a tested First Frontier vertical slice, not the complete seven-kingdom game. This roadmap describes work still required; it does not represent unimplemented systems as delivered.
