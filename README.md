# WILDVERSE ADVENTURE

**Created by Amuzah Promax**

An original 3D wildlife exploration adventure built with Godot 4.3 and designed with mobile controls in mind.

## Current gameplay systems

- Main menu, four playable explorer profiles (including Amuzah Promax) and four expedition-region choices.
- Original colourful explorer cast, Professor Kato and his research lab, sky pilot Zuri, and roaming Rogue Surveyor opponents.
- Procedurally assembled 3D environment with forest, moving grass and trees, beehives and bees, river, waterfall, bridge, trails, rocks, mountains, town and snowy region.
- Moving wildlife: elephant, giraffe, zebra, lion, buffalo, hippo, crocodile, monkey, arctic fox and birds.
- Touch D-pad controls, keyboard movement, sprint with stamina, jump, smooth-follow camera and a pause overlay.
- Seven unique landmark discoveries and four one-time research collectibles. Glowing field markers must be approached before interaction.
- Saved field journal, collected-item inventory, discovery progress and credits.
- Mission claims and discovery milestone rewards; unique discoveries and pickups cannot be farmed repeatedly.
- Low, balanced and high 3D rendering scale options plus master audio mute control.
- Local save data stored on the device using Godot ConfigFile.

## Progress and currency

Credits (CR) are fictional in-game points. They are not cash and cannot be withdrawn. Landmark discoveries and research items award credits once. Mission and milestone payouts are also one-time. Progress is stored locally on the device.

## Run the project

1. Download or clone this repository.
2. Open Godot 4.3 or a compatible Godot 4.x release.
3. Import the project.godot file.
4. Press F5 to start from the main menu.

## Visual-quality direction

The next production step is to replace the remaining procedural stand-ins with licensed PBR glTF/GLB assets, rigged character and animal models, physically-based lighting, authored environment materials, animation state machines, vehicle models and collision meshes. See `docs/QUALITY_ROADMAP.md` and `assets/README.md` before adding any external asset. The Amuzah Promax explorer is now selectable in-game with a signature field outfit and name tag; its face and final realistic model are not yet a likeness. A clear reference photo is required before creating that likeness.

## Validation and development status

A GitHub Actions workflow now imports the project, launches the main menu and launches the 3D world in headless Godot 4.3. Check the Actions tab for the actual result of those tests.

This is still an early playable prototype, not a finished commercial-quality game. Many characters, animals, vehicles and environmental props are procedural stand-in meshes rather than professionally textured, rigged assets. Vehicle driving, advanced combat/AI, voice/music, advanced animation, optimized physics collisions and extended story missions still require production work. The repository's headless checks must pass, and the game still needs visual testing on the target Android device.

## Quality roadmap

The staged production plan, acceptance checks and realistic 3D asset pipeline are documented in docs/QUALITY_ROADMAP.md. External model sources and license tracking are documented in assets/README.md and assets/ASSET_REGISTER.csv.

## Credits

Game creator: **Amuzah Promax**
