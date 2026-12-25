# DEMON — Honest Feature Audit (baseline 2.25.0)

This file is an implementation audit, not a feature wishlist. A feature is marked **Implemented** only when source code shows working behavior; an event message or resource pulse alone is not full implementation.

## Important scope finding

The current repository does **not** contain a numbered catalogue of 300 ideas. The only consolidated list found in code is the 30-theme list in `DemonWorldSystems.kt`. That class chooses one theme periodically and emits a `WorldPulse`; its own comments have been corrected to clarify that these are event prototypes, not proof of 30 complete mechanics. Do not report “300 ideas implemented” until there is a traceable checklist and each item has evidence.

## Audit of the 30 known world themes

| # | Theme | Status | Evidence / gap |
|---:|---|---|---|
| 1 | Buried civilizations | Partial | Random event awards research/gold/artifact; no persistent, visible ruin site or exploration path. |
| 2 | Climate and seasons | Partial | Seasons/weather affect some resources and visible rain/snow; no full climate simulation. |
| 3 | Battlefield remains | Partial | Event grants salvage resources; no persistent battlefield debris objects. |
| 4 | Realm history | Partial | Reputation/research pulse; no persistent chronological event history per rival realm. |
| 5 | Rebuilding settlements | Partial | Resource-gated event; no persistent damaged settlement state and construction animation. |
| 6 | Dragon breeding | Partial; repeatable offspring added | The first egg hatches into a juvenile. Afterward the nest can produce additional young dragons on a timer, capped at five extra offspring. Young dragons move, hunt nearby enemies, fire low-damage bolts, and their count is saved. Still missing breeding pairs, genetics, age stages, sex/compatibility, and a full population lifecycle. |
| 7 | Dragon territory | Partial | Adult dragon patrol/attack behavior exists and juvenile/additional dragons join nearby hunts; no territory map or contested territory ownership. |
| 8 | Dragon temperament | Code added; build pending | Persistent temperament changes with food, season, and nearby enemies; it affects the dragon's combat damage. Visual personality animations and richer individual traits remain missing. |
| 9 | Anti-dragon defence | Partial | Event can alter resources/defences; no dedicated anti-dragon units/tactics demonstrated. |
| 10 | Dragon fossils | Partial | Event grants artifact/research; no visible fossil discovery site. |
| 11 | War logistics | Partial | Supplies influence resource/army events; no full supply-route simulation. |
| 12 | Terrain chokepoints | Partial | Events can damage enemies; no pathfinding or battle AI demonstrably evaluating chokepoints. |
| 13 | Siege engineering | Partial | Existing wall/tower combat and event effects; no full siege-engine units and deployment loop. |
| 14 | Tactical commanders | Partial | Event modifies battle outcomes; no persistent commander entities with orders/traits. |
| 15 | War refugees | Partial | Pulse can change population/resources; no visible refugee group, shelter assignment, and integration loop. |
| 16 | Daily life | Partial | NPCs move and have role goals/hunger/morale; no complete household schedules, relationships, and persistent individual histories. |
| 17 | Local festivals | Partial | Happiness/resource event; no visible festival scene or NPC participation. |
| 18 | Rumours/misinformation | Partial | Happiness/reputation event; no rumour sources, spread graph, or player response loop. |
| 19 | Independent spies | Partial | Scouts explore and events grant intelligence/research; no persistent spy network, detection, or counterintelligence. |
| 20 | Succession crisis | Partial | Heir-ready/dynasty counters exist; no contested succession, claimant factions, or dynasty tree. |
| 21 | Elevation/height tactics | Missing/partial | No confirmed elevation-aware terrain/pathfinding combat in the current core. |
| 22 | Bridges and roads | Partial | Roads and moving travellers exist; bridge objects, damage, and repair routes are not a complete mechanic. |
| 23 | Underground world | Missing as a playable world | Event can grant stone/iron/artifact; no rendered traversable underground map. |
| 24 | Maritime trade | Partial | Trade-themed resource pulses; no visible ships, ports, or sea routes. |
| 25 | Unknown lands | Partial | Quest/reputation rewards; no persistent unexplored regions that the player can visit. |
| 26 | Cosmic events | Partial | Eclipse-themed event rewards; no verified persistent sky event that changes world visuals/gameplay beyond event effects. |
| 27 | Adaptive enemy | Partial; code added, build pending | A persistent adaptation value rises when enemies face three or more towers and can cause extra castle damage; it does not yet model broader player habits or strategic counter-plans. |
| 28 | Living forest | Partial; code added, build pending | Persistent forest health regenerates by season/weather and directly scales worker wood production; tree-by-tree visible growth, depletion and regrowth are still missing. |
| 29 | Migrating giants | Partial | Resource event only; no visible migrating giant-creature entities. |
| 30 | Simulation while away | Previously missing; now implemented in code, build pending | Saves a timestamp and applies up to 120 offline game-days to resources, seasons, population, reputation, and limited raids when the game is reopened. Needs build and device verification. |

## Newly coded mechanics in the current change set (APK not yet verified)

- **Forest ecology:** forest health is persisted, recovers or declines with season/weather, and scales worker wood production.
- **Population welfare:** low food or water lowers happiness; comfortable reserves can raise it.
- **Dragon temperament:** persistent temperament responds to scarcity and nearby combat; a sufficiently bold dragon can damage nearby attackers.
- **Enemy adaptation:** enemies gradually adapt to tower-heavy defences and may inflict additional castle damage.
- **Verification boundary:** these changes are committed to source, but must remain **build-pending** until GitHub Actions succeeds. No device test has been performed.

## Other verified code-level systems

- **Implemented/partial:** 3D scene, castle/walls/towers, visible workers/guards/scouts, role markers, basic role-based NPC goals, adult dragon patrol/hunting, first juvenile hatch, repeatable timed additional offspring (maximum five), nearby enemy hunting for young dragons, saved offspring count, rival castles/residents/travellers, day/night lighting, weather particles, seasons, resource economy, era progression visuals, save/load, and event log.
- **Not equivalent to full implementation:** names in a list, status messages, a one-time resource reward, a counter, or an abstract event are not a visible/interactive world mechanic.
- **Not verified by this audit:** all 300 historical ideas, because a complete 300-item source list was not found in the repository or retrievable conversation context. This is a tracking gap, not evidence that the features exist.

## Rule for future work

For every idea, record: unique ID, player-visible result, simulation state, update logic, save/load behavior (where applicable), evidence in source, build result, and manual device test. Keep **Missing / Partial / Implemented / Build-tested / Device-tested** as separate statuses. Never promote an idea to “implemented” based only on a class name or event message.


## New forest/ecology implementation batch — source committed, build pending

The following mechanics were added to the **Android Kotlin game loop** (not only to the idea list):

- **Seasonal soil moisture:** persistent soil-moisture state responds to rain, storms, summer heat, and winter.
- **Drought stress:** very low soil moisture reduces forest health regeneration and produces a warning in the live game status.
- **Climate-linked food economy:** enough workers with healthy soil moisture increase stored food slightly; severe dryness causes a real food loss, which can then affect welfare.
- **Wildfire risk:** hot, dry summer conditions increase a persistent risk value; rain reduces it.
- **Fire prevention by workers:** a workforce of at least six with sufficient water lowers wildfire risk each simulation pulse.
- **Wildfire event and consequences:** at high risk, the game either consumes five water to suppress the fire with a small forest loss, or applies a larger forest-health loss when response capacity is insufficient.
- **Save/load:** soil moisture, wildfire risk, and wildfire event count are saved and restored; water spent on suppression is deducted from the actual water resource.

**Status:** source changes committed on `godot-migration`; Android build and device behaviour are not yet verified. These mechanics do not yet create burnt-tree visuals or a player-issued replanting action, so those parts remain incomplete.


## Godot engine ecology port — source committed, build pending

The ecology batch has now also been implemented in `GODOT_MIGRATION/scripts/demon_simulation.gd`, rather than only in the legacy Kotlin/LibGDX game:

- Soil moisture persists in the simulation and changes with season and weather.
- Drought lowers forest health and stored food.
- Summer heat and wind raise wildfire risk; rain/storms lower it.
- Workers plus water can suppress a wildfire, consuming water; otherwise the fire causes larger forest-health and morale losses.
- Soil moisture, wildfire risk, and wildfire count are included in the simulation save data and restored through the existing generic realm-state loader.
- The Godot HUD now displays soil moisture, wildfire risk, and the number of wildfire events.

**Verification status:** code committed; Godot Android export and runtime behavior are not yet confirmed. Burnt-tree meshes/visual flames and a player-initiated replanting command are still not included in this batch.
