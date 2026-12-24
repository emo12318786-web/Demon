# DEMON — Android kingdom survival game

Demon is an Android kingdom-survival project focused on autonomous villagers, guards, exploration, combat, and a roaming dragon.

## Engine status — important

- **Current installable release baseline:** Kotlin + LibGDX. The existing **Build Demon APK** workflow still builds this engine.
- **Unity migration project:** [UNITY_MIGRATION/](UNITY_MIGRATION/README.md) is now included on `main`, with a Unity project manifest, prototype gameplay scripts, and a dedicated Unity Android build workflow.
- **Unity APK status:** not yet confirmed built or tested. The Unity workflow requires a repository Actions secret named `UNITY_LICENSE`. Run **Build Demon Unity Prototype APK** from the Actions tab after configuring that secret. A successful run should publish the `Demon-Unity-Prototype-APK` artifact.
- The Unity prototype uses package ID `com.demon.realm.unityprototype` so it can be tested side-by-side with the existing game. It is intentionally **not** signed or identified as an update to the current production app. Do not uninstall the current game or expect this prototype to update it.

## Build the existing LibGDX APK

1. Open the repository's Actions tab.
2. Run **Build Demon APK**.
3. Download the `Demon-debug-APK` artifact from a successful run and extract `app-debug.apk`.

## Build the Unity migration prototype

1. Configure a valid Unity license in repository Actions secrets as `UNITY_LICENSE`.
2. Open Actions and run **Build Demon Unity Prototype APK**.
3. Confirm the run completes successfully, then download `Demon-Unity-Prototype-APK`.
4. Install it as a separate prototype. It is not a replacement for the existing save/signature-compatible release.

The Unity project must pass an actual Unity Editor import, Android build, and on-device test before it can be called the new game engine release. See [UNITY_MIGRATION/README.md](UNITY_MIGRATION/README.md) for scope and known gaps.
