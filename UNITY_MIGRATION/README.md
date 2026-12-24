# Demon — Unity migration prototype

The initial Unity migration prototype has been merged into `main` for visibility and continued development. The existing LibGDX Android game remains the current release baseline; this merge does **not** replace it or produce a verified Unity APK.

## Current status
- Early Unity project skeleton and runtime-generated vertical slice.
- Runtime scene: blocky terrain, castle, forest, villagers, guards, raiders, and a roaming dragon.
- Basic autonomous villager needs and work loops, simple combat, player movement, day/night lighting, and local prototype save/load.
- This is a foundation for testing architecture, **not** a feature-complete port and not yet a release APK.

## Open in Unity
1. Install a supported Unity 6 editor and the **Android Build Support**, Android SDK & NDK Tools, and OpenJDK modules. See the [official Android setup](https://docs.unity.com/en-us/engine/6000.0/manual/platform-specific/android/getting-started/sdksetup).
2. Open the `UNITY_MIGRATION` folder as a Unity project.
3. Press Play. The scene is created at runtime by `DemonBootstrap`.
4. For Android, select Android in Build Profiles/Build Settings, use the Universal Render Pipeline only after device profiling, and initially test with conservative graphics settings.
5. The prototype uses keyboard input in the editor and a simple touch-drag movement fallback on mobile. Input handling and project settings still need validation in Unity Editor.

## Not yet implemented or verified
- Unity Editor import/compilation and Android APK build have not been run or verified in this environment.
- No production voxel/chunk system, robust navigation/pathfinding, full population/family simulation, diplomacy, technology progression, dragon breeding, world streaming, or LibGDX save converter is included yet.
- The current LibGDX APK remains the release reference until Unity compile, on-device performance, save compatibility, and signing/update behavior are tested.

See `MIGRATION_AUDIT.md` for the detailed scope and acceptance gates.