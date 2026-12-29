# BLACKOUT

**ZENX Technologies · Android action prototype**

BLACKOUT is a third-person action/adventure prototype set in Northbridge after a city-wide infrastructure failure.

## Current playable milestone
- Procedurally generated night-time city, roads, buildings, lit windows, streetlights and abandoned vehicles.
- Third-person character controller and follow camera.
- Three rescue-signal objectives with proximity interaction.
- Landscape mobile layout and Android export preset.
- BLACKOUT app icon and automated GitHub Actions APK build.

## Controls
- **Left side:** drag to move the character.
- **Right side:** drag to rotate the camera.
- **Interaction button:** activate a rescue signal when close to it.
- **Keyboard testing:** WASD to move, E to interact.

## Run in Godot
Open this folder in Godot 4.8.x and run `main.tscn`. The project uses the Mobile renderer.

## Android APK
The GitHub Actions workflow builds an Android APK after pushes. Open the repository's **Actions** tab, select the latest **BLACKOUT Android Build** run, and download the `BLACKOUT-Android` artifact after the run succeeds.

For local export, install the matching Godot export templates and Android export dependencies, then select the **Android** preset.

## Roadmap
1. Stabilize the Android prototype and validate device performance.
2. Replace placeholder geometry with authored 3D assets and character animations.
3. Add mission scripting, NPC survivors, sound and save data.
4. Develop the separate multiplayer mode only after the single-player foundation is stable.

This is an early playable prototype, not a finished game. Multiplayer services and production-quality assets are not implemented yet.
