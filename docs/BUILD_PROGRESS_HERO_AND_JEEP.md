# Current build milestone

This milestone adds the selectable Amuzah Promax creator-explorer profile and the first controllable vehicle prototype.

## Hero profile
- Amuzah Promax is selectable in the four-card explorer screen.
- The selection is saved through the existing GameState save.
- The world uses a signature forest-green/gold expedition outfit, utility gear, and an overhead name tag.
- The current mesh is still a procedural placeholder. The finished facial likeness and realistic rigged model require a clear reference photo and a dedicated GLB asset.

## Field jeep
- The field jeep is now a controllable CharacterBody3D vehicle prototype with a collision body, chase camera, wheel rotation, acceleration, reverse, braking and steering.
- Approach the jeep near Explorer Camp and tap VEHICLE to board. Tap VEHICLE again to leave.
- The on-screen D-pad steers and drives while seated. Keyboard WASD/arrow keys work for testing.
- The gyro-plane and river rescue boat remain scenery prototypes and are not yet pilotable/drivable.

## Validation
The GitHub Actions pipeline imports the project, launches the menu, and launches the 3D world in headless Godot 4.3. This is an automated startup test, not a replacement for visual and touch testing on the target Android phone.
