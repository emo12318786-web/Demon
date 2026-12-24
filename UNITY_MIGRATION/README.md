# Demon — Unity migration prototype

This is a **parallel prototype branch**. The existing LibGDX Android game on `main` is intentionally unchanged.

## Current status
- Unity project skeleton and runtime-generated vertical slice.
- Runtime scene: blocky terrain, castle, forest, villagers, guards, raiders, and a roaming dragon.
- Basic autonomous villager needs and work loops, simple combat, player movement, day/night lighting, and local prototype save/load.
- This is a foundation for testing architecture, **not** a feature-complete port and not yet a release APK.

## Open in Unity
1. Install a supported Unity 6 LTS editor and the **Android Build Support**, Android SDK & NDK Tools, and OpenJDK modules. See the [official Android setup](https://docs.unity.com/en-us/engine/6000.0/manual/platform-specific/android/getting-started/sdksetup).
2. Open the `UNITY_MIGRATION` folder as a Unity project.
3. Press Play. The scene is created at runtime by `DemonBootstrap`.
4. For Android, select Android in Build Profiles/Build Settings, use the Universal Render Pipeline only after device profiling, and initially test with conservative graphics settings.
5. The prototype uses keyboard input in the Editor and a simple touch-drag movement fallback on touch screens.

## Architecture direction
- `DemonBootstrap`: creates the test world and wires systems together.
- `VillagerAgent`: need-driven, role-driven local behaviour.
- `DragonAgent`: roaming/target selection and short-range attack.
- `RealmSaveSystem`: versioned JSON save payload in local PlayerPrefs for the prototype only.

## Migration rules
- Keep the LibGDX `main` branch as the known-good baseline until the Unity prototype passes review.
- Do not copy old Kotlin classes mechanically. Extract domain rules into engine-independent specifications, then implement/test C# systems.
- Before any release, implement robust save migration, Android performance profiling, accessibility/touch UI, automated tests, and signing continuity decisions.
- An APK from this Unity project cannot automatically update the existing LibGDX app just because the package name matches: package ID, signing certificate, version code, and saved-data compatibility must all be checked.

## Next milestones
1. Open/import and compile in Unity Editor; fix any importer/compiler issues.
2. Run on a real mid-range Android phone and profile CPU/GPU/RAM/thermal behaviour.
3. Replace placeholder primitives with voxel/chunk rendering and authored assets.
4. Implement deterministic tick-based world simulation and off-screen simulation.
5. Add pathfinding aware of walls/gates, economy/population persistence, diplomacy/war, breeding, and regression tests.
6. Only consider replacing the current release after a successful on-device acceptance test.
