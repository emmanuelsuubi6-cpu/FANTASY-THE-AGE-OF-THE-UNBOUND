# ELYNDRA Release Checklist

## Build integrity
- [ ] CI static validation passes.
- [ ] Godot project opens without import or script errors.
- [ ] Headless First Frontier scene boot succeeds.
- [ ] Windows x64 export completes and embeds required resources.
- [ ] Android ARM64 debug APK exports and installs via ADB.
- [ ] iOS Xcode project exports and opens in the installed Xcode version.
- [ ] SHA-256 checksums verify.
- [ ] Build commit, engine version, preset and export logs are retained.

## Gameplay smoke test
- [ ] New game, continue and save work.
- [ ] Dialogue branches and quest stages persist.
- [ ] Combat, dodge, guard, Ember, boss phases and ending choices work.
- [ ] Journal and HUD are readable at supported resolutions.
- [ ] Touch controls work concurrently with movement and release held keys on focus loss.
- [ ] Offline and interrupted-save behaviour are tested.

## Windows
- [ ] Test clean Windows 10 and 11 machines.
- [ ] Verify keyboard/mouse and supported controller input.
- [ ] Confirm GPU, frame pacing, resolution changes and alt-tab behaviour.
- [ ] Add code signing before public distribution.

## Android
- [ ] Test low-, mid- and high-tier ARM64 devices.
- [ ] Verify landscape/immersive mode, touch target sizes and safe-area margins.
- [ ] Test install, upgrade, uninstall/reinstall, permissions and save retention.
- [ ] Test suspend/resume, incoming calls, thermal throttling and long sessions.
- [ ] Confirm Vulkan/device compatibility and memory budget.
- [ ] Replace CI debug signing with a protected production keystore before store submission.

## iOS
- [ ] Set the real Apple Team ID and bundle identifier in Xcode.
- [ ] Configure signing identity and provisioning for physical devices.
- [ ] Build and install on supported iPhone and iPad models.
- [ ] Test suspend/resume, safe areas, rotation policy, memory and thermal behaviour.
- [ ] Archive and validate distribution package with the Apple account owner.

## Product and legal
- [ ] Privacy policy, telemetry consent, age rating, store copy and support contact reviewed.
- [ ] Asset and IP rights documented.
- [ ] Accessibility and localization review completed.
- [ ] Known limitations and release notes published.
