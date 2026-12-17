# ELYNDRA — Gameplay and Simulation Systems Specification
**Systems contract | v1.0**

This document defines implementation invariants and acceptance criteria. Values are tuning proposals, not immutable lore.

## Player identity and progression
A player record contains stable ID, schema version, display identity, species, origin, attributes, learned disciplines, equipment, inventory, currencies, needs, reputation, quests, relationships, properties and discovery flags. Species and origin provide distinctive starting context without permanently locking careers or relationships.

There are no permanent classes. Skills advance through use, training, mentors, books, crafted tools, quests and discoveries. Mastery has diminishing returns and needs more than repeated low-value actions. Training may cost time, materials, reputation, injury risk or magical corruption.

**Acceptance:** hybrid builds preserve earlier discipline progress; major capabilities have at least one non-combat path to learn.

## Combat
An attack defines input window, stamina/Aether cost, startup, active frames, recovery, reach, poise damage, tags and interrupt rules. Defence defines timing, direction, stamina cost, invulnerability window and failure response. Enemies communicate intent through clear animation, sound or telegraph.

Boss data includes stable ID, tags, rarity, threat rank, health/poise, moveset, phases, telegraphs, passives, active abilities, ultimate, enrage, resistances, weaknesses, reward table, death behaviour and mercy/binding policy. Type, rarity and threat rank are separate concepts.

**Acceptance:** each boss has learnable counterplay, a testable phase transition and a deliberate weakness. Combat resolution is deterministic and local to the player's game session.

## Magic
A spell defines school, source, form, delivery, target rules, element, modifiers, cost, cast time, cooldown, mastery, failure behaviour and legal/social consequences. Invalid combinations fail legibly and do not silently consume resources. Forbidden magic can cause corruption, injury or faction consequences with counterplay.

## Survival and needs
Hunger, thirst, fatigue, temperature, injury, illness, poison, sleep debt and magical corruption use normalized values with environment- and activity-dependent rates. Thresholds create warnings, penalties and critical states. Food, water, shelter, clothing, medicine and rest offer explicit remedies.

Offline catch-up is capped and must not kill a character without warning, grace rules or explicit opt-in survival mode.

## NPC identity, schedules and memory
An NPC record includes stable ID, name, species, age band, role, home, workplace, schedule, needs, personality, goals, relationships, faction, inventory, state and bounded memory log. Memory is event-based and selective: event, participants, location, time, confidence, emotional weight, decay policy and disclosure rules. An NPC must not know what they could not witness or plausibly learn.

Relationships are multidimensional: trust, affection, respect, fear, obligation, rivalry and familiarity. Dialogue and actions update only relevant dimensions.

**Acceptance:** an NPC can remember a witnessed crime, forget low-value repetition, report evidence through plausible channels and change routines after a major event.

## Family and legacy
Partnership and marriage require consent and mutual relationship conditions. Parenting, education, household duties, family conflict, inheritance and succession are distinct systems. Children have age-appropriate routines and protected interaction content, never adult romance or sexual content.

Dynasties store lineage, names, traits, events, property interests, obligations and public reputation. Succession follows a selected will or kingdom law; contested succession becomes an authored political process rather than silent item loss.

**Acceptance:** inheritance cannot duplicate property or currency; successors can inspect the prior generation's legacy.

## Property and construction
A property has owner, parcel ID, rights, zoning, access, fee/tax state, structures, upkeep, residents, storage and transaction history. Construction defines footprint, terrain, materials, workers, duration, access, structural constraints and completion state.

Placement validates ownership, collision, terrain slope, road access and resource availability before committing. Storage has capacity limits. Single-player transactions are atomic: validate all inputs and capacity before changing inventory, currency or ownership.

## Economy and trade
Items have stable IDs, category, recipe, quality, durability, weight, volume, base value, regional demand and provenance where needed. Production consumes inputs and time. Markets respond to stock, demand, distance, season, taxes, route safety and local policy.

A transaction records buyer, seller, item, quantity, price, fee, time and settlement. Currency and inventory changes commit atomically. Duplication, rollback and disconnected-transaction exploits are release blockers.

## Factions, law and sovereignty
Factions track goals, hierarchy, territory, assets, obligations, relations, legitimacy and standing. Crime requires jurisdiction, evidence, witnesses, investigation and legal outcome. Diplomacy supports treaties, access, trade, war declarations and negotiated settlements.

Rulers are constrained by logistics, institutions, legitimacy and resistance. No player may permanently lock everyone else out of core progression.

## Quest and narrative state
Quest state is event-driven and versioned. Branch choices store input, context, timestamp and consequences. The central story is optional; regional and profession paths remain independently playable. Authored objectives may support combat, stealth, trade, crafting, persuasion or discovery. Failure changes state instead of silently blocking all play.

## World simulation
World time advances on a canonical server clock in shared play. Seasons, weather, ecology, production, migration and politics use bounded simulation steps. Near-field actors run detailed AI; distant actors use coarse updates and event summaries. Simulation should be replayable in tests from a world seed and event sequence.

## Persistence and network authority
Save envelope: schemaVersion, buildVersion, worldSeed, savedAt, player, worldClock, regionStates, actors, factions, economy, quests, inventory, equipment, relationships, properties, dynasties and discoveryFlags.

All game state is local and offline. Saves use atomic writes, rotating backups, checksums and migration chains. Quest rewards, inventory, currency, crafting, ownership and world changes commit atomically in the local save.

**Divinity invariant:** activeDivinityCount <= 1 per character. New acquisitions enter a sealed/inventory state. Replacement resolves the former authority before atomic commit. Validate the invariant on load.

## Offline single-player integrity

- No network request is required to launch, load, save, explore or complete any quest.
- Local save corruption must recover from a previous valid generation without duplicating rewards.
- Save migration must preserve character identity, quest flags, inventory, relationships, property and world-state events.
- Autosaves occur after major quest decisions, boss rewards, crafting transactions and safe rest; manual save is available outside combat and dialogue.
- The game must pause simulation when suspended or paused, and offline time must never silently kill or punish the player.

## Acceptance tests
- Complete the campaign with the device disconnected after installation.
- Verify save/load across application restarts and supported platform updates.
- Verify no profession, companion, property or ending requires a second player.
