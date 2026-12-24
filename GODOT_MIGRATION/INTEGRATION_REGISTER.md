# DEMON Godot migration — integration register

This register is the acceptance checklist for the Godot branch. It distinguishes implemented prototype systems from incomplete/visual-only systems; a checklist entry is not considered done until tested in an Android build.

## Core direction
- [x] Godot 4 Android prototype, separate application ID from the legacy LibGDX release.
- [x] Offline-first simulation tick and versioned local save for simulation resources, residents/jobs, factions, military, technology and dragon state (built visual objects are not fully reconstructed yet).
- [x] Touch tap selection, ruler move orders, camera drag/orbit, and horizontally scrollable action rows for narrow screens.
- [x] Resource costs for house, farm, tower, dragon nest, mine, and barracks.
- [x] Basic jobs, hunger/fatigue, job-based villager destinations, food shortage, morale, population growth, seasons/weather, research eras.
- [x] Basic neighbor faction state, diplomacy values, war pressure, siege damage/repair simulation.
- [x] Dragon nest gating, egg/hatchling counters, dragon strike prototype, and simple wing animation.
- [x] Basic trade, job reassignment, diplomacy, save/load, HUD faction/threat status, and ruler-versus-raider health/combat prototype.

## Required full-game systems — still need implementation and validation
- [ ] Replace placeholder primitives with detailed, animated Stronghold-Crusader-like buildings, characters, armor, weapons, dragons, terrain and VFX.
- [ ] Full third-person ruler controller: joystick/buttons, collision, camera follow, attack/defend commands, interact/pickup and return-to-own-castle.
- [ ] Navigation/pathfinding for every resident, soldier, scout, caravan, enemy and dragon across the whole map; no random idle wandering as a substitute.
- [ ] Autonomous life simulation: individual age, family relationships, childhood/adulthood, births, death, housing, work shifts, rest, food, health, morale and emergency reactions.
- [ ] Autonomous economy: farms, woodcutters, mines, workshops, kitchens, storage, resource hauling, caravan routes, taxes, prices and supply/demand.
- [ ] Building placement/blueprints, construction workers, upgrades, wall gates/corners, health, siege destruction, repair crews and defensive AI.
- [ ] Army simulation: infantry, archers, cavalry, scouts, formations, patrols, target selection, ranged/melee combat, damage, retreat, recruitment and equipment.
- [ ] Independent neighboring realms with their own population, production, armies, roads, caravans, alliances, wars, raids, trade and conquest.
- [ ] Real technology tree with unlocks and visibly different tools/weapons/transport across Stone, Iron, Medieval, Gunpowder, Industrial and Modern eras.
- [ ] Dragon life cycle: pathfinding and flight animation, hunting, attacks on hostile forces, nest defense, eggs, incubation, hatchlings, growth, breeding and multiple dragons.
- [ ] Larger continuous world with forests, mines, springs, rivers, resource nodes, varied terrain, fog, day/night, torches/lights, weather and discoverable locations.
- [ ] Persistent save/load of all residents and jobs, structures/health, resources, military, dragon state, factions/diplomacy, territories, technology, map and time; safe versioned migrations.
- [ ] Event log only for meaningful events (raids, births, deaths, research, construction, trade, diplomacy, discoveries), not noisy per-frame messages.
- [ ] Performance budget for mid-range Android: object pooling/LOD, capped simulation work, memory profiling, orientation/resolution testing and touch UI scaling.
- [ ] Automated Godot parse/import/export checks and actual Android smoke test; attach APK only after a successful workflow and test.

## Original design constraints to preserve
- Player is the ruler/devil of the realm and roughly 10x stronger than ordinary enemies.
- Residents, workers, soldiers and scouts should act independently; the player should not micromanage every task.
- World should be explorable in third person; user can roam while the settlement continues to simulate.
- Include both economic growth and military conquest; enemy realms also develop autonomously.
- Android and mid-range phones are the target; offline play and local save are required.
- Persian game language is required in the target design; avoid relying on network services for core gameplay.

## Current status
The branch contains an early playable prototype with several newly integrated mechanics, not a complete port. The ruler combat and NPC job destinations are simplified; villagers do not yet use navigation meshes or collision-aware pathfinding, dragon attacks are still abstract in the simulation, and built structures are not all reconstructed from save data. No successful Android export has been confirmed for the latest commits. Do not describe the game as feature-complete until all required systems are implemented and tested.
