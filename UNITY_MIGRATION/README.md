# Demon — Unity migration prototype

This folder is now on `main` and has a dedicated Unity Android build workflow. It is an initial vertical slice, not yet a feature-complete migration of the existing game.

## What is in this prototype
- Runtime-generated blocky terrain, keep, farm, workshop, trees, villagers, guards, raiders, and a roaming dragon.
- Simple villager needs and work loops, combat behaviours, ruler movement, day/night lighting, and local prototype save/load.
- Unity Package Manager manifest and an Editor build entry point that creates a bootstrap scene and builds an Android APK.
- GitHub Actions workflow: **Build Demon Unity Prototype APK** (`.github/workflows/build-unity-prototype.yml`).

## Build the Unity APK
1. Add a valid Unity license XML to the repository Actions secret named `UNITY_LICENSE`.
2. In GitHub, open Actions → **Build Demon Unity Prototype APK** → Run workflow.
3. Wait for the run to finish. Only a successful run with the `Demon-Unity-Prototype-APK` artifact proves that Unity produced an APK.
4. Install that APK separately from the current game. Its application ID is `com.demon.realm.unityprototype` so it does not overwrite the LibGDX app.

The GitHub workflow has been added but has **not yet been verified by a Unity Editor build**. Until a successful Unity workflow run and on-device test, do not consider the engine migration complete.

## Open in Unity
1. Install Unity 6 with Android Build Support, Android SDK & NDK Tools, and OpenJDK.
2. Open the `UNITY_MIGRATION` folder as a Unity project.
3. Press Play. The scene is created at runtime by `DemonBootstrap`.
4. For Android, use Build Profiles to select Android and test on a real mid-range phone.

## Not yet implemented or verified
- No Unity Editor import/compilation or Android APK build has been verified yet.
- No production voxel/chunk system, robust navigation/pathfinding, full population/family simulation, diplomacy, technology progression, dragon breeding, world streaming, or LibGDX save converter is included yet.
- Existing release remains LibGDX until Unity gameplay, performance, save compatibility, and signing/update behaviour are tested.

See the [official Unity Android build guide](https://docs.unity.com/en-us/engine/6000.6/manual/platform-specific/android/building-and-delivering/build-process) for Unity's Android build process.
