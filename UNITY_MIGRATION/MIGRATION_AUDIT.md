# Demon migration audit — LibGDX baseline to Unity prototype

This audit is based on the current repository source, not on the idea wishlist. Status means the mechanic has source evidence; it does not mean it is polished or fully balanced.

## Existing LibGDX baseline (keep on main)
- Android app currently uses Kotlin + LibGDX; package ID is `com.demon.realm`.
- Existing code includes a player/ruler, 3D primitive world, buildings, trees, dragon visuals/behaviour, combat and touch HUD.
- `DemonAdvancedSystems.kt` has stateful forest regeneration, welfare/economy deltas, dragon temperament, and enemy adaptation.
- `DemonWorldSystems.kt` explicitly calls the 30 world themes an event prototype layer. Some entries emit resource/status pulses rather than implement complete visible mechanics.
- `docs/DEMON_IDEA_AUDIT.md` is the current evidence-based catalogue for partial/missing mechanics. Keep it as a migration source of truth; do not treat every idea as already implemented.

## Unity prototype in this branch
- Runtime-created blocky test world, castle/farm/workshop/trees.
- Ruler movement: keyboard in Editor; basic drag-direction touch fallback on mobile.
- Villagers have hunger/rest, roles, simple utility goal selection and work counters.
- Guards/raiders and a dragon have rudimentary target selection and combat.
- Basic day/night light cycle.
- Prototype JSON persistence through PlayerPrefs for villager position and a few values.

## Explicitly not complete
- No verified Unity Editor import/compile or Android APK build has run in this environment.
- No production voxel/chunk system, navmesh/pathfinding, wall/gate-aware movement, full economy/population reproduction, family/relationship memory, diplomacy, technology eras, robust dragon breeding, world streaming, or offline simulation.
- The prototype save is not a migration of LibGDX saves.
- No claim is made that this branch is ready to replace the current APK.

## Porting map
| Existing domain | Unity target | Required acceptance evidence |
|---|---|---|
| Resources/buildings | RealmEconomy data model + tick systems | Resource conservation tests and visible production/consumption |
| Worker/scout/guard behaviours | utility/goal-based VillagerAgent + pathfinding | NPC can choose, reach, and complete goals without teleporting |
| Forest/season/weather | deterministic ecology and climate systems | repeated ticks change visible resources consistently |
| Dragon temperament/combat | dragon needs, memory, target selection, breeding lifecycle | documented behaviour tests, not only status text |
| Enemy adaptation/war | tactical state + supply lines + siege logic | enemy strategy changes in response to defences |
| Existing save | versioned import converter | old save loads and values match before any release |
| Android build | Unity Android build profile | install, update/signing check, 30-minute soak test and thermal/RAM report |

## First acceptance gate
1. Open this folder in the intended Unity 6 editor.
2. Resolve compiler/import errors before adding art or packages.
3. Confirm runtime world and movement in Editor.
4. Build and install a development APK on a real mid-range Android phone.
5. Measure FPS, memory, heat, startup time, save/load, and touch reliability.
6. Only then proceed with deeper simulation and consider release replacement.
