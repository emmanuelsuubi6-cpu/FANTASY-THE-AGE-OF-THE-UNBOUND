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
