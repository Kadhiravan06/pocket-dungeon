# Pocket Dungeon MVP

## Product direction

Build an offline-first, Android-focused top-down real-time roguelike in Flutter + Flame. Runs should be replayable and support two session lengths. Start single-player; keep game state and commands explicit and independent of Flutter/Flame presentation so multiplayer can be explored later without implementing networking now.

## Core loop and modes

Choose Quick or Normal → enter a seeded dungeon → move, attack, and dodge readable enemy attacks → clear rooms and choose temporary upgrades → defeat the boss → earn permanent Embers on success → spend them on capped stat upgrades or cosmetics → start another run.

- **Quick:** one floor, two combat rooms, then a boss; target about 2 minutes.
- **Normal:** three floors, two combat rooms per floor, then a boss; target about 10 minutes.
- Durations are tuning goals, not timers. Use a small authored encounter/template pool with seed-driven selection.
- Every floor offers one of two temporary upgrades: heal, attack power, or dodge recovery.

## MVP mechanics and content

- One hero and one attack. Left virtual joystick moves; right-side attack and dodge buttons. Attacks auto-target the nearest visible enemy within range; without a target they follow facing direction. Dodge follows movement, or facing while stationary.
- Enemy wind-up telegraphs its target area for 0.65 seconds. Dodge lasts 0.23 seconds with a 0.38-second invulnerability window. Timings are initial tunable values.
- Three reusable enemy archetypes: melee chaser, ranged attacker, telegraphed charger; one final boss reuses the established attack language.
- Failure ends the run without permanent payout. The existing profile remains.
- Each successful Quick clear awards 1 Ember; Normal clear awards 5. No failure payout.
- Embers buy at most two +10 max-health ranks and two +5% attack ranks, plus non-combat cosmetic dyes. Costs are explicit and capped. Verify that upgrades do not trivialize either mode.
- Use placeholder shapes first. Defer extra heroes, biomes, narrative, online systems, accounts, cloud saves, social features, ads, and payment SDKs.

## Touch controls and presentation

- Portrait-first single arena view with a left virtual joystick and right-side attack/dodge controls.
- Show health, room/floor progress, attack areas, enemy health, pause, and a distinct victory/defeat result.
- Provide pause/resume and a between-floor upgrade choice.
- Test safe areas, small screens, visual contrast, and touch target sizes on Android.

## Boundaries and persistence

- Pure-Dart game core owns seeded generation, run mode, player/enemy state, timers, combat, telegraphs, temporary upgrades, room progression, terminal results, and payout calculation.
- Flame adapter translates input and draws the latest core state; Flutter widgets own home, HUD, pause, results, and profile/shop screens.
- Profile persistence is local and versioned: Ember balance, upgrade ranks, cosmetic unlocks, and equipped cosmetic. Persist no mid-run state or cloud data in the MVP.
- Future multiplayer seam: explicit game commands, deterministic seed, explicit state, stable entity IDs. Do not add sockets, rollback, server authority, or speculative networking.

## Technical stack

- Flutter stable pinned through `.mise.toml`, Flame for 2D game loop/rendering, and `shared_preferences` for a small local profile.
- Do not add further dependencies without a concrete MVP requirement.
- Flutter and Android SDK/JDK are installed. Use JDK 21 for Gradle builds; the dedicated Pixel 6/API 36 test AVD is controlled through the project-local Mobile Canvas integration. Do not erase/delete any existing virtual device.

## Testing and verification

- Unit tests: seeded reproducibility, aim-assist target selection, dodge/invulnerability boundary, telegraph resolution, death/victory, room progression, mode payouts, profile caps/purchases/serialization.
- Widget tests: mode selection, pause/results, upgrade/shop interactions.
- Run `dart format`, `flutter analyze`, `flutter test`, and Android debug/release build checks. Manually run both modes on an emulator or device and retune from completed-run observations.
- Tune run lengths, combat readability, and payout rates after observing complete runs with both fresh and upgraded profiles.

## Milestones

1. Install/verify Flutter and Android build tooling; establish the Flame shell.
2. Implement the pure-Dart seeded rules/state core and unit tests.
3. Build the touch-control combat screen and complete Quick run.
4. Add Normal run, temporary upgrades, pause, and win/defeat flow.
5. Add success-only Embers, capped upgrades/cosmetics, local profile persistence, and tests.
6. Validate and tune both modes on Android; document how to run and the funding direction.

## Release status

- Formatting, analysis, all 14 tests, and an Android release APK build pass.
- The release APK was signature-verified and launched on the Pixel 6/API 36 test AVD. Quick mode, movement, pause/resume, and the loss/results flow were exercised.
- A brief manual Quick attempt ended in defeat after 16 seconds with sparse input. Full-run balance and hands-on Normal-mode playtesting remain outstanding; existing automated tests cover Normal progression.
- GitHub distribution uses a release-mode APK with the current debug signing configuration. This is suitable for direct testing/sideloading, not Play Store distribution; keep the signing key consistent for future APK updates.

## Funding recommendation

Do not monetize the MVP. Once the core loop is fun, prefer a one-time full-game/optional content unlock over intrusive ads. An open-source release with a donation page is a viable alternative. Keep all funding choices out of core gameplay and avoid payment SDKs until there is evidence the game merits that complexity.
