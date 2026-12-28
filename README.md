# WILDVERSE ADVENTURE

**Created by Amuzah Promax**

An original open-world 3D wildlife and frontier adventure built with Godot 4.3 and designed for mobile controls.

## Current systems in this branch

- Mobile touch D-pad movement, sprint, jump, health, stamina, local save and camera following.
- Explorer profiles including the creator character, Amuzah Promax.
- Procedural forest, river, waterfalls, mountain, ice, lab, original town and new frontier settlements.
- Wildlife, companion characters and Rogue Surveyor patrol opponents.
- Protection equipment: punch, bow and arrows, stun rifle, stun sidearm and field knife. Attacks target Rogue Surveyor machines only.
- Transport prototypes: drivable jeep, horseback riding, river boat and gyroplane, using common mobile boarding/drive controls.
- Horse gait animation, saddle, bridle and stirrups; boat console/deck; light aircraft runway.
- Frontier town houses, saloon, ranch/stables, outpost, harbour, trader and an adult fictional companion, Mira.
- In-game-credit trading post; disabled premium USD collection catalogue until a compliant billing setup is ready.
- Saved badges, relationship progression, regional mission campaigns and repeatable frontier contracts.

## Open-ended progression

The mission journal includes regional discoveries and repeatable frontier contracts. The current campaign has more than a dozen regional objectives, while field activities, transport use, trades, friendly social interactions and machine-defence activities contribute to persistent badge progress. Further regions and story chapters can be added without a fixed final completion state.

## Important visual-quality status

The current horse, town houses, saloon, boat, plane, weapons and many existing environment/character props are still **procedural 3D blockouts**. They are not the finished realistic 3D art target.

The next art-production stage is to import and validate the researched licensed GLB assets:
- Rigged horse with idle/walk/canter/rear clips and saddle attachment.
- PBR boat, aircraft, cars and houses with Android-sized LODs.
- Rigged characters and opponents with animation state machines.
- PBR environment textures, detailed terrain, vegetation and lighting.

Researched candidates, per-asset licensing, Godot requirements and payment constraints are documented in:
- `docs/FRONTIER_EXPANSION_AND_COMPLIANCE.md`
- `assets/README.md`
- `assets/ASSET_REGISTER.csv`
- `THIRD_PARTY_NOTICES.md`

The researched Warhorse Lite and Tevy assets are not yet imported in this branch. The current procedural transports are functional prototypes, not final photorealistic assets.

## Payment status

In-game credits are fictional and cannot be withdrawn. The store's working supplies use credits. USD premium items are visible as a proposed catalogue only; no Mastercard data or payments are collected. A Uganda merchant account, payment gateway verification and compliant platform billing integration are still required before premium digital sales can be enabled.

## Run the project

1. Open this repository in Godot 4.3 or a compatible Godot 4.x release.
2. Import `project.godot`.
3. Press F5 to start from the main menu.

## Validation

GitHub Actions validates project import/script parsing, main menu startup, 3D world startup, combat behaviour and frontier expansion behaviour. Headless CI success does not replace a live Android visual/touch-control and performance test.

This remains an expanding early game prototype—not a finished commercial-quality release. The visual target remains realistic 3D, and each imported asset must pass license, import, LOD, collision, visual and Android tests before the final-quality milestone is claimed.
