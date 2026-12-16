# Known Limitations and Build Status

This repository is an early production foundation plus a compact playable systems prototype. It is not a completed commercial-scale open-world RPG.

- Browser gameplay uses node-based exploration and tactical combat, not 3D real-time action.
- Visuals are original CSS interface art; no marketplace art/audio/animation is bundled.
- NPC schedules, economy, ecology and politics are design contracts, not full autonomous simulations.
- Local browser storage is not a production-grade cloud or cross-device save system.
- Binding and Divinity are demonstrators with simplified balancing.
- UE C++ source is starter scaffolding and requires integration/compilation against a concrete UE5 version.
- No Android APK, iOS IPA or Windows installer is produced by source commits alone.

Production dependencies: Unreal Engine, platform SDKs, signing identities, device QA, production art/audio/animation, localization, accessibility, legal review and release operations.

Do not label a build release-ready until it is reproducibly packaged, tested on target hardware, signed where required and passes release gates.
