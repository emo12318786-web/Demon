# Demon — Godot migration branch

This is an **early migration prototype**, isolated from the shipped LibGDX app. It is not a complete port of the current game.

## Current vertical slice
- Godot 4 project with a mobile-friendly GL Compatibility renderer.
- Stylized 3D settlement, defensive walls, keep, roads, farm, forest and resource buildings.
- Placeholder ruler, villagers, raider and a dragon that patrols the settlement.
- Basic HUD and tap-to-select unit prototype.
- Android export preset uses a separate package ID: `com.demon.realm.godotprototype`. It must not overwrite the installed LibGDX app.

## Not yet implemented
Full voxel/chunk terrain, persistent save migration, robust navigation/pathfinding, real combat, economy simulation, family/population growth, research eras, diplomacy, dragon breeding/nest, and full touch camera/character controls remain future work. Do not describe this prototype as feature-complete.

## Build
The GitHub Actions workflow in `.github/workflows/build-godot-prototype.yml` attempts an Android debug export. A successful workflow and downloadable APK must be verified before calling the build complete.
