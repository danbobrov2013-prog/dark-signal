# BLACKOUT

**A ZENX Technologies game prototype**

BLACKOUT is a third-person action/adventure prototype set in Northbridge, a city after a widespread infrastructure failure. The first playable milestone focuses on exploration, mobile movement, and rescue-signal objectives.

## Current prototype
- Procedurally generated night-time city blocks, roads, windows, street lighting and abandoned vehicles.
- Third-person player controller with touch movement and camera-look zones.
- On-screen interaction control.
- Three world objectives and a simple mission-completion state.
- Android landscape export preset.

## Open in Godot
Use Godot 4.7 or a compatible 4.x build with the Mobile renderer. Import this repository as a project and run `main.tscn`.

## Android
Install the matching Godot export templates and Android export dependencies, then export using the **Android** preset. GitHub Actions also contains an Android build workflow; check its run logs and artifact after each push.

## Scope
This is an early playable foundation, not a finished realistic-graphics game. Multiplayer, character animation, authored assets, audio, save data and online services are later milestones.
