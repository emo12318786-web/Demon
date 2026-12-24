# Original Demon → Godot integration ledger

This file is the migration ledger for bringing the **existing Demon game** and the complete idea backlog into the Godot project. The Godot branch is the target runtime; the old LibGDX code is a source/reference, not a second game to launch.

## Source of truth retained in this branch
- Original Android/LibGDX game: `app/src/main/java/com/demon/realm/DemonGame.kt`
- Original advanced stateful mechanics: `app/src/main/java/com/demon/realm/DemonAdvancedSystems.kt`
- Original 30-theme world event layer: `app/src/main/java/com/demon/realm/DemonWorldSystems.kt`
- Complete 300-item backlog: `docs/DEMON_300_IDEAS.md`
- Evidence-based baseline audit: `docs/DEMON_IDEA_AUDIT.md`
- Current Godot target: `GODOT_MIGRATION/`

## Ported into the Godot simulation in this change set
- **Forest ecology:** persistent forest health, season/weather-dependent regeneration, and wood production scaled by forest health and living woodcutters.
- **Population welfare:** food/water shortage reduces happiness and morale; sufficient reserves improve welfare.
- **Dragon temperament:** persistent temperament reacts to scarcity, season and nearby threats; a bold dragon reduces threat pressure.
- **Adaptive enemy:** enemies adapt to tower-heavy defenses and can increase siege damage.
- **Water reserve:** persisted and consumed by the population simulation.
- **Save compatibility:** the new state is stored in the versioned `realm_state` dictionary and loaded when present, preserving older saves that lack these keys.
- **HUD observability:** water, forest health, dragon temperament and enemy adaptation are shown in the live HUD.
- **Realm development:** the new infrastructure project API, economy effects and welfare/health/realm variables are present in `demon_simulation.gd`; the HUD exposes a project-cycle action.

## Important limits
A source entry, variable, event message or button is not proof of a complete gameplay feature. Several original features and all remaining ideas still require deeper implementation. The 300-item backlog is retained intact, but this ledger does **not** falsely mark all 300 as done.

## Acceptance states
Use these exact states for each backlog item:
1. **Missing** — no meaningful Godot behavior yet.
2. **Partial** — some state or simplified behavior exists.
3. **Implemented** — gameplay effect, visible result, and required save/load behavior exist.
4. **Build-tested** — the current Godot Android export succeeds.
5. **Device-tested** — verified on a real Android phone.

## Required migration gates
- Port every meaningful mechanic from the original LibGDX implementation rather than copying Kotlin files into Godot and calling them integrated.
- Walk through IDs D001–D300 in `docs/DEMON_300_IDEAS.md`; give each item an implementation location and an honest acceptance state.
- Connect each mechanic to world presentation, simulation, player controls and save/load where applicable.
- Run the Godot headless import/export workflow after each coherent batch; fix parser/type errors before adding more features.
- Smoke-test launch, movement, build/upgrade, NPC work, combat, dragons, save/load, offline progression and memory/performance on a mid-range Android device.
- Keep the original LibGDX app and its package ID untouched until the Godot replacement passes the device gate.

## Current honest status
**Integration in progress; not feature-complete.** The stateful mechanics listed above have been ported into Godot source, but this commit set still needs a successful Android build and device testing. Full navigation, independent realm economies, tactical army/siege AI, visible era-specific equipment/vehicles, complete family lifecycle, dragon breeding/growth, large-world streaming and numerous D001–D300 items remain incomplete.
