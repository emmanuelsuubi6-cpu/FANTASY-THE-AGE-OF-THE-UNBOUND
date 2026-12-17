# First Frontier — playable story prologue

## Format

A responsive, self-contained browser action RPG rendered with original canvas illustration. No downloaded art, external game framework, build tool, or network connection is required. Keyboard and touch input share the same game state. Save data is local to the browser.

## Story

In the rain-soaked western march of Aurelion, three supply wagons disappear. A light burns below Briarwood, and the dark answers with the voice of a child who has not yet been found.

1. **A Road Gone Quiet:** Matriarch Elowen asks the Wayfarer to investigate. The player can promise to bring the missing child home or press Elowen for what she is hiding.
2. **Tracks Beneath the Ferns:** A Briar Stalker guards the broken courier cart. It can be fought or allowed to flee. The cart holds a glass signal lens and a child’s mitten; the lens carries the road east.
3. **The Watch Still Listens:** Captain Ivo at Old Watch recognizes the voice in the signal as his dead brother. The player can direct the signal to the shrine or turn it toward Greyhaven to warn its people.
4. **A Shard in the Root:** At the Sundered Shrine, an inscription reveals that the sentinel has held a breach closed for generations. Soryn of the Verdant Covenant offers a pact or a warding mark.
5. **The Vault Remembers:** The Vault Warden has three readable phases. Its frontal plates blunt ordinary strikes; the three pylons charge a resonance attack. The player may disable those pylons, expose the core, and survive a final resonance phase.
6. **What the March Remembers:** The Warden can be left free to guard the sealed breach, asked to enter the player’s sigil as an independent bound mind, or have its ember taken as the player’s sole active Divinity. A failed binding leaves the Warden free to refuse again. The ending persists into free exploration.

## Gameplay systems in this slice

- Continuous four-direction exploration, region landmarks, route chart, local journal, bestiary, equipment inventory, and readable interaction prompts.
- A named Wayfarer with selectable Human, Sylvan, Stonekin, Drakari, Umbral, Tideborn, or Aether-touched lineage and four origins. Origin and lineage adjust starting supplies or attributes.
- Real-time stamina-based strikes, a heavy attack, a dodge, guarding, a ranged Ember spell, telegraphed enemy attacks, enemy recovery windows, a staggerable boss, and boss phase changes.
- Health, stamina, Aether, experience, levels, weapon reinforcement state, rations, water, tonics, herbs, ore, shards, and crowns.
- Food and water reduce gradual survival pressure; the clear stream refills the waterskin. Defeat causes retreat rather than character deletion.
- Four learnable disciplines, Compact/Covenant standing, a binding choice with entity consent, and a single-active-Divinity rule.
- Autosave, manual save, and local continuation for this browser.

## Deliberate scope

This release is a polished browser prologue and vertical slice for the First Frontier. It does not implement the full seven-continent world, autonomous faction/economy simulation, companion campaign, complete spell-construction system, or native Unreal gameplay. Those remain separate production milestones; see [KNOWN_LIMITATIONS.md](KNOWN_LIMITATIONS.md) and [ROADMAP.md](ROADMAP.md).

## Native Windows 3D adaptation

The separate Godot project in native/AetheriaFrontier/ retells the same chapter as a third-person 3D action RPG. It includes Greyhaven, the courier road, Old Watch, the Sundered Shrine, and a single connected Vault arena. Character movement uses Godot's 3D physics body; Forward+ rendering adds dynamic shadows, rain, fog, emissive rune lights, shader-driven wind and water, and a generated ambient drone.

The player follows the lens, speaks with Ivo and Soryn, encounters the Briar Stalker, breaks three resonance pylons, and fights the Vault Warden through three phases. The ending changes with the player's promise, warning, covenant, and choice to leave the Warden free, bind it by consent, or claim its Ember Authority. Progress autosaves to the platform's user-data folder.

This adaptation uses procedural meshes and is a focused single-player vertical slice. It is separate from the browser implementation and the Unreal starter module. It does not include production animation, voiced dialogue, a full seven-continent world, multiplayer, or clean-device release QA. See [KNOWN_LIMITATIONS.md](KNOWN_LIMITATIONS.md).



## Field guide (0.6.0 development)

The in-game field guide is opened with Tab and provides:
- **Quests:** current chapter objective, branching choices, three side stories, companion status and local calendar.
- **Pack:** equipment summary, provisions, gathered materials, crowns and progression ranks.
- **Atlas:** player coordinates and named landmarks from Greyhaven to the Sealed Vault.
- **Codex:** the Firstborn, Seven Seals, Eternal Soul, Verdant Covenant and Vault Warden.
- **Help:** keyboard/touch controls, survival loop, companion commands and offline-save notes.

The guide also includes a manual local save action. Keyboard shortcuts: I opens Pack, M opens Atlas, K opens Codex, Tab opens Quests. This is a functional in-game text atlas and codex, not a fully illustrated navigable map.


## Optional dungeon: Whispering Hollow

Unlocked after reaching Old Watch, the arch east of the watch leads to a compact optional echo chamber. Recover three memory echoes, then leave through the marked return point. Completion grants 55 crowns, two field tonics and 70 experience. Echo collection and completion are stored in the offline save. The chamber is a compact handcrafted encounter space, not a multi-floor dungeon.


## Save slots

The title screen offers three independent local journey slots. Each slot writes its own save and backup file. Continue loads the selected slot; a new journey resets its quest, dungeon, companion and calendar state without deleting the other slots. The field guide's Save Journey action performs a manual save. There is no cloud sync or network dependency.


## Equipment progression

The Greyhaven workbench now offers up to three ranks of Marchsteel blade forging and travel-leather reinforcement. Weapon ranks increase light/heavy strike damage; armor ranks reduce incoming damage. Costs scale by rank and consume Ironwood, Moonleaf and crowns. Equipment ranks are stored in the local save and displayed in the Pack page.


## Illustrated atlas update (0.6.1 development)

The Atlas tab now renders a local 384 × 384 illustrated map texture. It traces the Greyhaven courier road to Old Watch, the Sundered Shrine and the Sealed Vault, marks the Whispering Hollow branch, and places the player's current position. The image is generated locally and works offline.


## New Age+ replay

After completing an ending, the player can begin a New Age+ cycle. The chapter restarts while retaining discipline level, weapon/armor ranks and Fieldcraft progression. The returning player begins with at least 75 crowns. The Briar Stalker and Vault Warden are tougher, and enemy strikes deal increased damage. The New Age+ state is saved locally.


## Companion covenant revive

With the Verdant Covenant active, Soryn can prevent one lethal defeat per in-game day. The revive restores 55 health, full stamina and at least 35 Aether, then enters a short support cooldown. A second lethal hit on the same day sends the player back to Greyhaven as usual. The cooldown day is persisted.


## Portable journey backups

From the field guide, Export writes the selected slot to a user-chosen .elyndra file. Import validates the file and schema before copying it into the selected slot, preserving that slot's previous save as its backup. Keep exported files in a safe location; this feature does not upload them to a cloud service.


## Wayfarer Homestead

A small plot east of Greyhaven can be purchased for 80 crowns. The basic shelter can be improved with 4 Ironwood and 60 crowns to add a fenced garden, covered porch and lantern. The owned home provides a safe rest that restores vitality, stamina and Aether, advances the local calendar and renews fieldcraft sites when their regrowth interval is met. Ownership and improvements persist in the local save.


## Mossfield Market

Mara runs a small local market. Trail rations cost 8 crowns and field tonics cost 14 crowns. Gathered Ironwood sells for 6 crowns; Moonleaf and Sunmoss each sell for 4. Market transactions are offline and update the selected local save immediately.


## Combat difficulty

The Settings tab provides a persistent combat-difficulty multiplier from 0.75× to 1.50×. It scales enemy strike damage and major encounter durability. The preference is stored per local save slot and applies immediately to subsequent encounters.
