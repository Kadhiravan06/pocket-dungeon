# Pocket Dungeon

## Project brief

Build a standalone, Android-first real-time roguelike dungeon game in Flutter. The core appeal is short, replayable runs, with an option for longer sessions. Start as an offline, single-player game.

## First-session handoff

When opening this project in a fresh Copilot session:

1. Read this file and inspect the project directory and available Flutter/Dart tooling.
2. Recreate the implementation plan in `PLAN.md`, including the core loop, touch controls, short and long run targets, game-state/rendering boundaries, screens, local persistence, testing, milestones, and a funding recommendation.
3. Then begin implementing the MVP in the same session. Do not wait for another prompt after writing the plan.

The short and long run durations are product decisions to propose in `PLAN.md` (current targets: Quick about two minutes, Normal about ten minutes). Keep the first build small enough to become playable early.

## MVP boundaries

- Implement real-time movement and combat that work well with touch controls.
- Support both short and long single-player runs.
- Keep the game playable offline; do not require accounts, a backend, or network access.
- Defer multiplayer, matchmaking, cloud saves, social features, ads, and payment SDKs.
- Leave a modest seam between game rules/state, input, and Flutter presentation so multiplayer can be explored later. Do not build networking abstractions or speculative infrastructure now.
- Define the roguelike mechanics and content scope in `PLAN.md` before implementing them; avoid expanding scope beyond the agreed playable MVP.
- Successful runs grant permanent Embers; failed runs grant none. MVP progression includes capped permanent stat upgrades and cosmetics, with local persistence. Use `PLAN.md` as the detailed source of truth for the initial payout and costs.

## Technical and quality expectations

- Use Flutter and Dart, following the toolchain and repository conventions discovered in the project.
- Prefer a small, testable game-state/core layer separate from widgets and rendering.
- Keep generated run state reproducible where practical, and make run state explicit enough to support saving or replay decisions later.
- Add focused tests for game rules and run-mode behavior. Run formatting, analysis, and tests relevant to each change.
- Do not add dependencies, services, extensions, or credentials without a clear MVP need.

## Funding direction

Recommend a sustainable model in `PLAN.md` after considering the audience and scope. Favor a one-time unlock or optional content over intrusive ads; an open-source release with a donation page is also acceptable. Do not implement monetization before the core game is fun and tested.

## Integrations and safety

- Project plugins are enabled in `.github/copilot/settings.json`: `game-design` supplies game-design skills, and `mobile-canvas` supplies local Android emulator controls through MCP.
- The project `.mcp.json` configures the Dart Tooling MCP server for Flutter lifecycle tools. It requires a compatible Dart SDK; the toolchain was not on `PATH` when this project was prepared, so verify availability before relying on it.
- Flutter stable is pinned in `.mise.toml`; invoke it through `mise exec -- flutter ...`. In this environment, use the installed JDK 21 at `~/Android/jdk-21` for Android Gradle builds; the default Java 27 currently fails Gradle script parsing.
- The marketplace lists `game-design` as MIT-licensed and pins its external source revision. `mobile-canvas` is also MIT-licensed, controls local devices, and requires Android SDK `emulator`, `avdmanager`, and `adb` on `PATH`.
- Prefer project-local configuration. Do not change user-global Copilot settings.
- Review the source and permissions of any additional skill, plugin, or MCP before enabling it; avoid overlapping capabilities and unrelated access.
- Mobile emulator controls can change or erase virtual devices. Do not erase/delete devices without explicit user confirmation.
- Do not place API keys, tokens, or other secrets in project files.
