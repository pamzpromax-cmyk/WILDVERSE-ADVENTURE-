# WILDVERSE ADVENTURE

**Created by Amuzah Promax**

An original open-world 3D wildlife and frontier adventure built with Godot 4.3 and designed for mobile controls.

## Current gameplay systems

- Mobile touch movement, sprint, jump, health, stamina, local save and third-person camera following.
- Explorer profiles, including the creator character, Amuzah Promax.
- Procedural forest, river, waterfalls, mountains, ice, research lab, original town and frontier settlements.
- Wildlife, companion characters and Rogue Surveyor patrol opponents.
- Protection equipment: punch, bow and arrows, stun rifle, stun sidearm and field knife. Attacks target Rogue Surveyor machines only.
- Transport systems: drivable jeep, horseback riding, river boat and gyroplane, using the existing shared boarding and control systems.
- Horse saddle and tack, boat console/deck, aircraft runway and propeller controls.
- Frontier buildings, saloon, ranch/stables, outpost, harbour, civic hall and trader.
- In-game-credit trading post; disabled premium USD collection catalogue until a compliant billing setup is ready.
- Saved badges, relationship progression, regional mission campaigns and repeatable frontier contracts.

## Imported mobile 3D assets

The build pipeline fetches **26 pinned GLB models** before Godot imports the project. The models are bundled in the APK and loaded locally at runtime; the installed game does not need an internet connection to display them.

The current set covers a horse, three transport models, frontier buildings and a saloon/town hall, three rigged NPC model types, wildlife including African elephant, lion, giraffe, zebra, hippopotamus, crocodile, monkey and Cape buffalo, plus other frontier wildlife and regional vegetation.

The horse file currently bundled is Mint's realistic static White Horse GLB. Its existing controller supplies scripted movement feedback; this particular GLB does not include a skeleton or true walk/run animation clips. A fully rigged animated horse remains an art upgrade, not a feature this build claims to contain.

Model source URLs and license notes are in:
- `assets/3D_ASSET_SOURCES.md`
- `assets/ASSET_REGISTER.csv`
- `THIRD_PARTY_NOTICES.md`

Tevy and Mint assets in the runtime pipeline are documented as CC0 1.0. The imported models replace selected blockouts; they do not mean every part of the game is finished or photorealistic.

## Remaining visual and release work

Some terrain details, environment props, structures, weapons, opponent visuals, animal locomotion, story content, sound, music and effects still need production iteration. The project remains an expanding early game prototype, not a finished commercial release.

## Open-ended progression

The mission journal includes regional discoveries and repeatable frontier contracts. Field activities, transport use, trades, friendly social interactions and machine-defence activities contribute to persistent badge progress. Further regions and story chapters can be added without a fixed final completion state.

## Payment status

In-game credits are fictional and cannot be withdrawn. Working supplies use game credits. Premium USD items are a proposed catalogue only; no Mastercard data or payments are collected. A Uganda merchant account, payment gateway verification and compliant platform billing integration are required before premium digital sales can be enabled.

## Run the project

The GLB models are downloaded by the build pipeline rather than stored as binary files in Git. On a machine with Node.js 22, npm and curl:

1. Install glTF Transform: `npm install --global @gltf-transform/cli`.
2. Run `bash scripts/fetch_mobile_assets.sh` from the repository root.
3. Open `project.godot` in Godot 4.3 and allow resource import to finish.
4. Press F5 to start from the main menu.

For desktop Android export with Godot 4.3, install OpenJDK 17 and the Android SDK/export dependencies described in the [Godot 4.3 Android export guide](https://docs.godotengine.org/en/4.3/tutorials/export/exporting_for_android.html). The checked-in CI workflow creates a debug-signed arm64 APK, not a production Play Store release.

## Validation

GitHub Actions is configured to run three sequential, independent Godot 4.3 validation passes. Each pass fetches and imports the pinned assets, parses scripts, starts the main menu and 3D world, and runs the asset, combat, frontier/transport, daily-reward/profile and regional-campaign smoke tests. Headless CI cannot replace visual, touch-control and performance testing on a physical Android device.
