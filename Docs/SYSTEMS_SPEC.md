# Systems Specification
Version 1.0 | Gameplay contracts

## Boss classifications
Types: Sin, Primordial, Divine, Demonic, Dragon, Undead, Beast, Elemental, Abyssal, Human, Colossal, Construct, Arcane, Celestial, World, Hidden, Corrupted, Faction. Multiple tags allowed.
Rarity: Common, Uncommon, Rare, Epic, Legendary, Mythical, Divine, Primordial.
Rank: E, D, C, B, A, S, SS, SSS, EX.
Type describes nature; rarity describes scarcity/status; rank describes assessed threat. They are independent axes.

## Boss data
Required fields: stable ID, display name, type tags, rarity, rank, level band, health/stamina/poise, moveset, phase definitions, AI profile, resistances, weaknesses, reward table, death behavior and binding policy.
Every boss has a signature mechanic, passive, active abilities, signature moves, ultimate, phase transitions, enrage behavior, weakness/resistance profile and personality.

## Psychology
Attributes normalized 0..100: fear of death, pride, intelligence, cunning, willpower, greed, loyalty, hatred, desperation and self-preservation. Personality biases tactical choices, surrender, dialogue and mercy; it never replaces tactical evaluation.

## Mercy and binding
Mercy request eligibility checks consciousness, communication, transferable essence, defeat state, personality and lore flags. Binding success separately checks vessel compatibility, ritual quality, player attributes and entity resistance.

Prototype formulas, attributes 0..100:
requestChance = clamp(base + fear*0.18 + desperation*0.22 + selfPreservation*0.12 - pride*0.16 - willpower*0.10, 0, 95)
bindingChance = clamp(ritual + charisma*0.10 + wisdom*0.12 + intelligence*0.12 + willpower*0.10 + arcaneAffinity*0.16 + luck*0.05 - entityWill*0.18 - vesselMismatch, 5, 95)
These are tuning parameters, not canon. Roll only after eligibility; communicate outcomes.

## Binded progression
Dormant -> Awakened -> Resonant -> Sovereign -> Transcendent. Each stage has unlock criteria, ability budget, dialogue state, loyalty/desire state and save representation. Loyalty is not mind control. Rebellion requires narrative cause, warning and counterplay.

## Divinity invariant
activeDivinityCount <= 1 is a hard invariant, enforced by domain services and validated on load. New acquisition enters sealed/inventory state. Replacement validates candidate, resolves former Divinity disposition, then commits atomically. Failed rituals leave the prior state unchanged.

## Equipment
Rarity: Common through Primordial plus Unique and Transcendent special classifications. Rank: E through EX. Reinforcement +0..+20: +0 unreinforced, +1..5 Basic, +6..10 Advanced, +11..15 Master, +16..20 Exceptional. Infusion, Awakening and Binding have separate compatibility gates.

## Survival and persistence
Needs use normalized 0..100 with rates by time, activity and environment. Thresholds create warning, penalty and critical states. Rest does not cure poison or illness without treatment. Offline catch-up is capped and avoids lethal surprise.
Save envelope: schemaVersion, buildVersion, worldSeed, savedAt, player, worldClock, regionStates, actors, factions, economy, quests, inventory, equipment, boundEntities, divinities and discoveryFlags. Use atomic writes, rotating backup, checksum and migration chain.
