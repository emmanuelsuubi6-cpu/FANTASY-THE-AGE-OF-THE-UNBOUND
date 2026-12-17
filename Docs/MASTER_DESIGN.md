# ELYNDRA — Master Game Design Document
**The Age of Eternity | Creative and systems foundation | v1.0**

## 1. Product identity
**Genre:** Single-player fantasy action RPG, open-world life simulator and sandbox.  
**Platforms:** Windows PC and Android prototype; future console targets.  
**Camera:** First-person and third-person are intended production options. The current native slice is third-person.  
**Play style:** Fully offline single-player campaign and sandbox. No accounts, multiplayer, online dependency, live service or server requirement.

### North-star promise
ELYNDRA is a world where the player chooses what a meaningful life looks like. A hero, farmer, architect, merchant, explorer, mage, parent, guildmaster, noble or monarch should all be valid identities. The main story invites participation; it does not own the player's time.

### Design pillars
1. **Self-authored life:** Identity grows through actions, relationships, work, discoveries and commitments, not a mandatory class.
2. **A world with memory:** NPCs, institutions and places respond to visible actions and retain proportionate memories.
3. **Consequential freedom:** Choices change access, trust, trade, local leadership and settlement futures.
4. **Meaningful density:** Regions prioritize handcrafted landmarks, layered routes, secrets and systemic activity over empty square kilometres.
5. **A complete solo life:** Every major system, reward and story path is designed for one player. Companions and NPCs provide social depth without requiring other human players.
6. **Distinct mythic identity:** The Firstborn, Eternal Soul, Seven Seals and kingdom cultures form one coherent original setting.

## 2. Cosmology and central narrative
The Firstborn brought life, time and magic into being. It was neither a simple demon nor a benevolent god. Its power was too fundamental for mortal institutions to understand. Seven ancient civilizations joined to bind it beneath the world. Each civilization became the foundation of a kingdom; each inherited a Seal, a duty and a partial version of the history.

The Seals are failing. Magic changes unpredictably, dead cities stir, dragons return, and people disappear near places where the world's memory is thin. The **Eternal Soul** is an unusual capacity to perceive and influence the ancient bonds. It is not a compulsory hero badge and does not make the player the only person who matters. Seven influential claimants have their own histories, interpretations and agendas.

## 3. The seven kingdoms

### Aetherion — The Human Kingdom
Royal courts, noble houses, fortified cities, tournaments, guild charters and dense trade routes. Its tension is whether political order protects ordinary people or preserves inherited power. Themes: authority, ambition and civilization.

### Sylvaris — The Elven Dominion
Ancient forests, living settlements, spirit paths, magical wildlife, old gods and long-lived houses. Its people disagree over whether the forest should adapt or remain inviolate. Themes: nature, memory and immortality.

### Drakmor — The Mountain Holds
Mountain fortresses, subterranean cities, vast mines, master forges, engineering guilds and colossal things beneath the stone. Wealth and craft carry status, but extraction has consequences. Themes: invention, endurance and legacy.

### Qasyr — The Sun Empire
Desert seas, oasis capitals, caravan roads, astronomical temples, buried libraries and ancient waterworks. Trade and scholarship compete with ruling-house monopolies. Themes: discovery, commerce and knowledge.

### Vinterra — The Frozen North
Glacial coasts, pine forests, longhouses, frozen oceans, dragon-haunted peaks and survival cultures. Communities value shared obligation, but old oaths can become chains. Themes: courage, survival and forgotten history.

### Thalassia — The Oceanic Kingdom
Island republics, coral cities, shipwrights, navigators, pirates, sea temples and underwater civilizations. Tidal routes shape politics and commerce. Themes: freedom, exploration and the unknown.

### Noctyra — The Shattered Realm
Corrupted valleys, fallen capitals, forbidden academies, fractured time and civilizations that should have remained buried. It is dangerous, but not every inhabitant is irredeemable. Themes: consequence, mystery and forbidden power.

Each kingdom contains capitals, secondary cities, villages, hamlets, forts, wilderness, dungeons, ruins and secret places. Regional identity comes from architecture, materials, clothing, food, law, music, ecology and social customs, not only colour palettes.

## 4. Player identity and progression
Playable peoples: Humans, High Elves, Wood Elves, Dwarves, Dragonkin, Beastfolk, Vampyric Bloodlines and Ancientborn. Species provide distinctive physiology and cultural context without permanently locking a player out of a profession or relationship.

The creator covers face, body proportions, height, build, skin, hair, voice, markings, scars, jewellery, background, childhood, starting culture and personality tendencies. Origin influences contacts, dialogue, knowledge and modest equipment, never permanent career access.

There is **no fixed class**. Progression grows through use, training, mentors, books, quests, crafted tools and discoveries. Martial disciplines, magic schools, trade skills and social skills can be combined. Power has costs: time, materials, injury risk, reputation, legal status or magical corruption.

## 5. Core gameplay loops
- **Adventure:** prepare → travel → observe → investigate → fight/negotiate/sneak → recover → report or keep the discovery.
- **Profession:** source materials → produce goods or services → establish quality and reputation → fulfil demand → reinvest in tools, staff and premises.
- **Life:** build a home → form relationships → participate in community → raise or mentor a family → preserve a legacy.
- **Settlement:** acquire a site → survey and plan → secure permits and materials → construct → attract residents → provide services → govern and defend.
- **Power:** join or create an institution → earn trust → build influence → negotiate, compete or command → live with the consequences.

Each loop needs a satisfying early-game version and a deeper long-term layer. None requires completion of the central narrative.

## 6. Combat, magic and exploration
Combat is readable, responsive and tactical. Weapons have distinct reach, commitment, recovery, stamina use and counterplay. Defence includes dodge, guard, parry and positioning. Enemies communicate intent with animation, sound and readable telegraphs. Bosses change behaviour by phase and reward learning, not only higher damage.

Magic combines school, form, delivery, target, element, cost, risk and mastery. Schools include elemental, nature, spiritual, divine, bloodline, rune, alchemical, forbidden and fundamental magic. Experimentation is encouraged, but combinations need clear rules and visible failure states.

Exploration combines landmarks, environmental storytelling, archaeology, ecology, traversal, dynamic weather and discoveries that can alter local knowledge or value.

## 7. Life, family and property simulation
Homes support ownership, renting, furnishing, storage, crafting stations and household routines. Family systems support courtship, consent, marriage, adoption where appropriate, parenting, education, inheritance and intergenerational relationships. Children are authored characters with needs and age-appropriate agency, never passive inventory.

NPC relationships are not a single affection score. Trust, affection, respect, fear, obligation, rivalry and familiarity are distinct and contextual. Romance requires compatibility, mutual choice, time and meaningful interaction.

Dynasties preserve names, property, stories, traits and social standing across generations. Succession rules are understandable and allow player choice. Family play is never a progression prerequisite.

## 8. Construction, economy and governance
Construction begins with modular homes and workshops and expands toward farms, roads, public buildings, walls, keeps and planned settlements. Building systems account for footprint, terrain, materials, structural requirements, labour, access, services and local rules.

Economies respond to production, stock, demand, transport cost, season, conflict, taxation and scarcity. Player businesses can hire NPC staff, fulfil contracts, build supplier relationships and gain local reputation. Trade needs anti-duplication controls and a readable market history.

Kingdom leadership is a late-game social role, not a simple level-up. Governance includes legitimacy, law, taxes, public works, diplomacy, succession, security and citizen welfare. Player rule is constrained by institutions, opposition, logistics and consequences.

## 9. Living-world simulation
NPCs have identities, roles, schedules, needs, homes/workplaces, relationships, memories, goals and faction ties. Detailed simulation runs near the player; distant actors use coarse time steps and event summaries. The player can discover evidence of off-screen activity.

The world advances through seasons, weather, harvest, migration, wildlife, trade, conflicts, construction and political events. Simulation rules are deterministic where practical, inspectable in logs and resilient to offline time jumps.

## 10. Narrative, offline play and technology
The central arc, **The Fracturing of Eternity**, is a web of regional paths, alliances, claimants and endings. It can be advanced, paused or ignored. Companions have independent goals and loyalty boundaries. Antagonists have coherent motives and can be negotiated with where the story supports it.

ELYNDRA is exclusively single-player and must be fully playable offline after installation. All quests, companions, professions, relationships, settlement systems and endings are designed for one human player. Local saves are authoritative. There are no online-only quests, account gates, multiplayer dependencies, live-service timers or network checks. Companions and authored NPCs provide party tactics and social depth.

The current playable frontier uses Godot 4.8. The Unreal C++ scaffold is retained for eventual production-engine evaluation, not represented as a compiled game. Final engine selection requires a measured prototype covering world streaming, animation, AI population, mobile rendering, build automation, source-control workflow and production cost.

## 11. Product boundary
The repository currently demonstrates one authored frontier chapter in native 3D and browser 2D. It is the first production slice, not the finished seven-kingdom game. Deep family simulation, large-scale city building, world simulation and production art require later milestones documented in ROADMAP.md.
