# Master Game Design Document
Version 1.2 | First Frontier production baseline

## Vision
Aetheria is a persistent fantasy world where players may become adventurers, artisans, traders, explorers, faction operatives, homesteaders or seekers of supernatural power. The world advances through schedules, ecology, trade, weather and political pressures whether or not the player is present.

## World
Seven continents:
- Aurelion: fertile heartlands, old crowns and contested roads.
- Sylvaris: ancient forests, living ruins and spirit covenants.
- Drakmor: volcanic ranges, dragon-blooded lineages and forge cities.
- Vharos: salt deserts, buried empires and caravan powers.
- Frostheim: glacial holds, long nights and survival cultures.
- Ashenreach: scarred lands, forbidden research and ash storms.
- Aetherfall: fractured sky-isles, unstable ley lines and Sundering scars.

The First Frontier is a borderland in Aurelion adjoining Sylvaris: Greyhaven, Mossfield, Briarwood, Old Watch, Sundered Shrine and Sundering Vault.

## Lore
Seven Primordials shaped existence. Their conflict, the First Sundering, fractured their power into Aether Shards. The Age of Unbinding brings unstable magic, ancient discoveries, political rivalries and signs of their return. The central story is optional.

## Player identity
Species, origin, background, culture, appearance and disciplines define identity. Origins influence starting equipment, contacts, dialogue and reputation, never permanently locking progression. Planned species: Human, Sylvan, Stonekin, Drakari, Umbral, Tideborn and Aether-touched.

## Combat
Readable character-action strings meet deliberate stamina and defense: weapon-specific light/heavy chains, dodge, parry, block, grapples, finishers, stagger, telegraphed enemy intent, multi-phase bosses and environmental opportunities. Responsive input, hit confirmation and readable recovery windows are mandatory.

## Magic
Modular schools include elemental, divine, spiritual, forbidden, fundamental, rune, bloodline and experimental magic. A spell defines form, element, delivery, modifiers, cost, risk and mastery. Combinations require compatibility rules and explicit failure outcomes. Forbidden magic may cause corruption and social consequences.

## Progression
Warrior, Knight, Rogue, Archer, Mage, Cleric, Ranger and Alchemist are foundational disciplines. Hybrids emerge through mastery and discoveries: Spellblade, Paladin, Shadowcaster and Dragon Knight. No permanent class selection.

## Survival
Hunger, thirst, fatigue, temperature, injury, illness, poison, sleep debt and magical corruption have staged, understandable effects. Food, water, shelter, clothing, medicine and rest provide counterplay.

## Simulation
NPCs have roles, schedules, needs, relationships, memories and faction affiliations. Near-field actors run detailed simulation; distant actors use coarse time-step updates. Economies respond to stock, demand, routes, weather and conflict. Wildlife uses habitat, food, threat and breeding rules. Political change is event-driven and auditable.

## Economy and factions
Gathering, crafting, quality, durability, trade, property, workshops, settlements and organizations share resource definitions. Kingdoms, guilds, faiths, criminal networks, armies and magical institutions track goals, assets, influence, relations and territory.

## Creatures and bosses
Creatures support ecology, hunting, study, taming and companionship where appropriate. Bosses have type tags, independent rarity and rank, signature mechanics, passives, actives, ultimate, phases, enrage, weaknesses, resistances, psychology, death behavior and binding eligibility.

## Binded entities and Divinities
Eligible defeated entities may request mercy. Negotiation, vessel compatibility and ritual success are distinct. Bound minds retain memories, personalities, desires, abilities and possible rebellion. Divinities are supernatural authorities; exactly one may be active. Replacement requires an explicit ritual and a resolved disposition for the former authority.

## Equipment
Rarity and rank are independent. Reinforcement spans +0 to +20. Infusion changes magical properties; Awakening reveals identity; Binding houses a living entity. These systems interact only through explicit compatibility rules.

## Narrative and interface
Hand-authored central and regional arcs coexist with companion stories and systemic events. Character, equipment, inventory, magic, skills, journal, map, crafting, factions, relationships and bestiary are first-class screens.

## Technical direction
UE5 target, modular C++ gameplay systems, Blueprint presentation/content, data assets/tables, World Partition for large regions, level streaming for interiors, Gameplay Tags/Abilities where appropriate, deterministic simulation inputs, versioned saves and automated tests.

## Multiplayer
Post-launch only. Keep architecture extensible without compromising single-player delivery.
