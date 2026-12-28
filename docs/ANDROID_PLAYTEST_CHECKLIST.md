# Android play-test checklist

This checklist is for the current Godot 4.3 prototype. It complements the headless CI workflow; it does not replace a real device test.

## Start-up
- Import the project in Godot 4.3 and run the main scene.
- Confirm the main menu opens without script errors.
- Open Character Select, choose Ranger, Tracker and Scout, and confirm each choice is retained.
- Open each of the four region choices and start an expedition.

## Exploration controls
- On a landscape Android screen, confirm the D-pad moves the explorer in all four directions.
- Hold SPRINT while moving; confirm stamina decreases and regenerates after releasing it.
- Tap JUMP; confirm the explorer jumps only while grounded.
- Walk close to a gold or blue marker; confirm the nearby prompt appears.
- Tap INTERACT; confirm the landmark or item is recorded once and grants the displayed credits.
- Return to the main menu, continue the expedition and confirm already collected objects do not respawn.

## Progress and settings
- Open Missions and Rewards; confirm claim buttons unlock only after the required unique discoveries.
- Open Inventory; confirm collected field items are listed.
- Change graphics quality and audio mute settings, leave Settings, and return to confirm selections persist.
- Pause and resume the expedition; confirm world movement stops while paused and resumes after unpausing.

## Environment and performance
- Visit the forest, river and waterfall, Professor Kato's lab, town, savannah habitat and ice region.
- Confirm terrain collision keeps the player on the ground.
- Check that bridges, trails and buildings do not cause unexpected falls or block movement.
- Observe frame rate, input responsiveness, heat and memory use on the target Android device.

## Release blockers
- The current procedural meshes are placeholders. Replace them with licensed/owned textured models and rigged animations.
- Add collision to interactable scenery and tune the terrain/bridge/water collision.
- Implement drivable jeep, gyro-plane and rescue boat, plus proper animal and opponent behaviours.
- Add sound effects, ambient audio and story/mission objectives.
- Finish device performance profiling and fix any bugs discovered in the play-test.
