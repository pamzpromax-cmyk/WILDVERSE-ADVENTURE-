# WILDVERSE ADVENTURE — REALISTIC 3D QUALITY ROADMAP

**Creative owner and playable explorer: Amuzah Promax**

## Quality promise

Do not label a feature complete merely because a coloured primitive or a moving placeholder exists. Each major character, creature, vehicle and environment asset must have a finished model, believable materials, correct scale, collision, animation or interaction where relevant, and a successful in-game test.

The game is being developed as a mobile-first 3D wildlife adventure. Visual quality must be balanced against stable frame rate, heat, memory and touch responsiveness on the target Android device.

## Stage 1 — Stable playable foundation

- Keep the current main menu, explorer selection, four regions, local saves, discovery journal, collectibles, missions and rewards.
- Make Amuzah Promax a first-class selectable explorer. Current status: selectable profile, signature placeholder outfit and name tag are in the project.
- Confirm the health, stamina, first-aid, pause and interaction loops in Godot.
- Replace development-only discovery and debug shortcuts with real proximity interactions.
- Test save migration and ensure no progress is lost when the game closes.

Acceptance: Godot imports cleanly; main menu and 3D world start; controls work; unique progress persists; no recurring script errors.

## Stage 2 — Hero characters and identity

- Build Amuzah Promax as the signature playable hero, based on a user-supplied reference photo only after the user provides one.
- Create an original, detailed face, hair, body proportions, skin and clothing; do not assume facial features from a name.
- Build Ranger, Tracker, Scout, Amani, Kito, Nia, Zuri, Professor Kato, Ice Ranger and opponents as distinct original characters.
- Use a proper humanoid skeleton and skin weights, facial materials and expression controls where feasible.
- Create clean animation clips: idle, walk, jog, sprint, jump, land, turn, crouch, interact, climb, swim, get hit, rescue and vehicle entry/exit.
- Use AnimationTree or an equivalent state system for smooth transitions; avoid rotating detached primitive limbs as the final animation system.

Acceptance: each hero is recognizable from all angles, has no visible mesh deformation at joints, and transitions naturally between movement states.

## Stage 3 — Realistic environments

- Replace primitive trees, boulders, grass, buildings and ice pieces with authored, textured assets.
- Use physically based materials with albedo, normal, roughness and ambient-occlusion maps where appropriate.
- Create layered terrain with real elevation variation, paths, forest clearings, river banks, cliffs, snow and cave interiors.
- Improve water with shoreline depth, transparent/refraction treatment where supported, foam, flowing detail and a proper waterfall volume.
- Add a controlled weather and time-of-day system: sunrise, daylight, sunset, night, rain, mist and snow where each region supports it.
- Add environmental sound zones and visual ambience such as wind, insects, birds, leaves and distant wildlife.
- Give buildings, rocks, bridges and trees suitable collision geometry.

Acceptance: the player can traverse the intended routes without falling through the world or passing through solid scenery; materials remain coherent under changing light.

## Stage 4 — Wildlife and living world

- Replace every animal stand-in with a distinct, proportionally accurate, textured and rigged model.
- Add species-specific movement: elephant gait and trunk, giraffe neck/head, zebra herd movement, lion stalking/resting, buffalo herd, hippo water behaviour, crocodile swimming, monkey climbing and bird flight.
- Add state-based wildlife behaviour: idle, graze, drink, flee, investigate, sleep and defend where appropriate.
- Use navigation and habitat boundaries to prevent animals wandering through buildings, cliffs or water where they should not.
- Add wildlife observation, field-guide entries, tracks, calls and safe-distance feedback.
- Make predator encounters readable and fair; do not rely only on invisible proximity damage.

Acceptance: animals visibly behave like different species, stay within plausible habitats and do not clip through terrain or props.

## Stage 5 — Vehicles and traversal

- Build detailed, original jeep, gyro-plane and rescue boat models with interiors, seats, wheels/rotors, control surfaces and collision shapes.
- Add enter/exit interactions, camera modes, mobile driving controls, braking, steering, acceleration and damage/recovery.
- Add road/terrain handling for the jeep, flight and landing states for the gyro-plane, and buoyancy/turning for the rescue boat.
- Tune handling on the target Android device and retain an on-foot fallback.
- Do not assume Godot VehicleBody3D alone will produce simulation-grade vehicle handling; the official documentation notes known limitations. Use a controlled custom controller or raycast suspension where higher fidelity is needed.

Acceptance: every vehicle can be entered, driven or piloted, stopped, exited safely and used to reach a real destination.

## Stage 6 — Story, missions and characters

- Write an original multi-chapter story featuring Amuzah Promax, Amani, Kito, Nia, Zuri and Professor Kato.
- Give Professor Kato's laboratory useful research stations, equipment, experiments and mission briefings.
- Add voiced or subtitled conversations, mission objectives, map markers, checkpoints and clear completion conditions.
- Add rescue, tracking, animal care, research, exploration and opponent encounter missions.
- Add a persistent world journal with discovered places, wildlife, story chapters and collected evidence.
- Ensure mission rewards are tied to actual objective completion and cannot be repeated by tapping a button.

Acceptance: a new player can follow a coherent story without needing developer instructions.

## Stage 7 — Sound, interface and accessibility

- Produce original ambient music, region ambience, footsteps, movement, water, wildlife calls, vehicle sounds, UI feedback and dialogue.
- Add volume sliders, mute, subtitle controls, sensitivity, button size and left-handed touch layout.
- Improve the HUD for landscape phone screens with safe spacing, readable text and high contrast.
- Add map/compass, objective tracker, inventory categories, equipment state and save feedback.
- Include pause, restart checkpoint, accessibility and clear exit behaviour.

Acceptance: essential feedback is available visually and audibly; mobile controls do not overlap core gameplay.

## Stage 8 — Performance and polish

- Use GLB/glTF scenes as the normal 3D asset delivery format.
- Create high-, medium- and low-detail models or use imported mesh LODs and visibility ranges.
- Instance repeated vegetation and small props; avoid unnecessary unique materials and real-time lights.
- Use sensible texture sizes, compressed texture imports, shadow distances and occlusion.
- Keep the current Compatibility renderer as the safe starting profile until tests prove the target phone supports a higher renderer reliably. Test renderer options on-device before changing the project default.
- Profile loading time, memory, frame pacing, heat and battery use in each region.
- Remove unused models, duplicate resources, debug triggers and placeholder content before release.

Acceptance: target Android device passes a sustained play session without crashes, severe overheating, uncontrollable frame drops or touch lag.

## Stage 9 — Release gates

1. Godot headless import and startup checks pass.
2. Every main menu, selection, mission, inventory, settings and pause path is tested.
3. All major world areas are visually inspected in the Godot editor and on Android.
4. All collisions, animations, interactions, vehicles, saves and mission states are tested.
5. All asset licenses are recorded in the asset register.
6. Android export, install, offline play, resume and save persistence are verified.
7. Only then create a release build.

## Current honest status

The repository is an early procedural 3D prototype with a working code foundation and headless validation. It is not yet a realistic finished game. The playable Amuzah Promax slot has been added, but its temporary mesh is not the final likeness. Detailed models, rigging, animation, vehicle gameplay, environmental polish and Android device testing remain substantial tasks.
