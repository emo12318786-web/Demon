# DEMON — Android kingdom survival prototype

You are the Demon ruler. The whole realm fears your power. Build an empire, gather resources, expand territory, and conquer weaker rival outposts. Workers build and gather autonomously, guards patrol and defend, and scouts explore for supplies.

## Build an installable APK with GitHub Actions

1. Open the repository's Actions tab and allow workflows if GitHub asks.
2. Open the **Build Demon APK** workflow and press **Run workflow**, or push a commit to `main`.
3. When the run succeeds, open it and download the **Demon-debug-APK** artifact. Extract the downloaded ZIP; install `app-debug.apk` on Android.

## Notes

- Prototype with touch controls, autonomous worker/scout/guard simulation, and local save.
- The game runs offline and saves progress locally.
- The APK is not included in source; GitHub Actions builds it.