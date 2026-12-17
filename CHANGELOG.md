# ELYNDRA 0.3.0 — First Frontier Update

## Gameplay
- Added harvestable Moonleaf, Sunmoss and Ironwood resource sites across the Western March.
- Added the Greyhaven fieldcraft bench with tonic brewing and trail-ration recipes.
- Added Fieldcraft progression. Rank 3 improves gathering and recipe yields.
- Persisted profession inventory, rank, experience and depleted gathering sites.
- Added fallback save recovery and validation/clamping for restored journey stats.
- Added a pulsing lunge telegraph and timed counterplay window for the Briar Stalker.
- Added player locomotion, idle breathing, sword-swing, and dodge pose animation.
- Added touch-drag camera look for mobile devices.

## Visuals and performance
- Desktop procedural PBR maps are 1024 × 1024; Android/iOS use 512 × 512 maps.
- Added mip chains and anisotropic sampling for PBR albedo, normal and roughness maps.
- Refined Briar Stalker silhouette with articulated limbs, horns, fangs, briar spine and hooked tail.
- Refined Vault Warden armor with layered pauldrons, forearm plates, waist armor, clawed hands, crown and a framed luminous core.
- Added a mobile render tier with reduced terrain density, foliage, rain particles, shadow distance and no volumetric fog.

## Platform packages
- Windows x64 executable package: unsigned; clean-machine and signing QA remain.
- Android ARM64: debug/sideload APK; Play Store release signing remains.
- iOS ARM64: Xcode project ZIP. CI validates the Xcode scheme and compiles the ARM64 iOS device target without signing. A device-installable IPA/App Store package requires the owner's Apple Developer signing identity and provisioning profile.

## Scope
This update improves the existing First Frontier vertical slice. It does not complete the long-term seven-kingdom open-world MMORPG, multiplayer services, full city/family simulation, production character animation system, or commercial release certification.


## 0.4.0 — Solo covenant companion

- Added Soryn's offline follow and wait stances after the Verdant Covenant choice.
- Added Captain Ivo's optional beacon-repair quest, with gathering requirements, persistent completion and rewards.
- Updated Windows, Android and iOS app versions to 0.4.0 (Android version code 3).
- Added a persistent companion stance and proximity-based restorative ward during exploration and combat.
- Added a journal companion status and the `C` stance control.
- Expanded smoke coverage to verify companion creation, healing and stance changes.
- Prevented overlapping platform builds from cancelling an in-progress iOS export.


## 0.5.0 — The Rootbound Names

- Added Soryn's third optional quest to restore the shrine's living archive.
- Added two-dawn fieldcraft resource renewal at camp, with regrowth state saved locally.
- Expanded the journal with all three optional story states.
- Updated app versions to 0.5.0 (Android version code 4) and save schema 7.
- Expanded integration coverage to validate the third quest and its rewards.


## 0.6.0 — The Hollow and the Field Guide

- Added the Whispering Hollow optional dungeon and three persistent memory echoes.
- Added the tabbed in-game field guide: quests, pack, atlas, codex, help and settings.
- Added three independent local save slots with per-slot backup recovery and manual saving.
- Added camera sensitivity, camera follow distance, ambience volume and field-guide text scaling.
- Added up to three ranks of blade forging and armor reinforcement with combat-stat effects.
- Expanded the headless smoke suite for dungeon completion, guide pages, settings, equipment crafting and save-slot isolation.
- Updated platform version metadata to 0.6.0 (Android version code 5).


## 0.6.1 — The March Atlas

- Added a generated illustrated atlas map with the main road, chapter landmarks, Whispering Hollow branch and live player position.
- Updated field-guide tab switching so atlas and settings controls display only on their own pages.
- Added a smoke assertion for atlas texture generation.
- Updated platform version metadata to 0.6.1 (Android version code 6).


## 0.6.2 — Controller Support

- Added left-stick movement and right-stick camera control.
- Added controller mappings for interaction, dodge, light/heavy attacks, Ember, companion stance and field guide navigation.
- Added controller mapping reference to the in-game Help page.
- Updated platform version metadata to 0.6.2 (Android version code 7).


### 0.6.2 follow-up — New Age+

- Added an ending-screen New Age+ option.
- Carries discipline level, weapon/armor ranks and Fieldcraft progression into a fresh chapter.
- Raises returning-player starting crowns and increases enemy durability/damage.
- Persists New Age+ state and tests the carryover path.


## 0.6.3 — Covenant's Last Breath

- Added Soryn's once-per-day revive when a lethal hit would defeat the player.
- Revive restores health, stamina and a minimum reserve of Aether, with a short companion healing cooldown.
- The revive day is persisted in the selected local save slot.
- Expanded gameplay integration tests for first revive and same-day cooldown.
- Updated platform version metadata to 0.6.3 (Android version code 8).


## 0.6.4 — Wayfarer's Backup

- Added file-based journey backup export and import from the in-game field guide.
- Validates backup readability, schema compatibility and required journey data before replacing the selected slot.
- Preserves the existing slot backup before import and reports failures without intentionally replacing a valid save.
- Expanded the headless integration suite to export, modify and restore a journey backup.
- Updated platform version metadata to 0.6.4 (Android version code 9).


## 0.6.5 — A Door in Greyhaven

- Added the purchasable Wayfarer Homestead plot near Greyhaven for 80 crowns.
- Added a second improvement tier with fenced garden posts, covered porch and lantern for 4 Ironwood and 60 crowns.
- Added home rest with full recovery and persisted day/night progression.
- Added home ownership status to the journal and homestead marker to the illustrated atlas.
- Expanded headless integration coverage for purchase, upgrade costs and home rest.
- Updated platform version metadata to 0.6.5 (Android version code 10).


## 0.6.6 — Mossfield Market

- Added Mara's local offline market with purchases for trail rations and field tonics.
- Added sale prices for gathered Ironwood, Moonleaf and Sunmoss.
- Integrated trade options into Mara's quest dialogue and persisted all inventory/crown changes.
- Expanded headless integration coverage for purchases and material sales.
- Updated platform version metadata to 0.6.6 (Android version code 11).


## 0.6.7 — Choose Your Trial

- Added a persistent combat difficulty slider from 0.75× to 1.50×.
- Difficulty scales incoming enemy damage and the Briar Stalker/Vault Warden durability.
- Added settings persistence coverage for the combat difficulty preference.
- Updated platform version metadata to 0.6.7 (Android version code 12).
