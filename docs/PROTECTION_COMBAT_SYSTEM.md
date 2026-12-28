# Wildverse Adventure — protection and combat milestone

## Included protection equipment

- **Punch:** short-range, no-ammunition defence.
- **Bow and arrows:** a launched arrow projectile with gravity and segment-based hostile hit checks.
- **Field stun rifle:** long-range targeted stun pulse with a brief impact flash.
- **Field stun sidearm:** shorter-range, faster targeted stun pulse.
- **Quiver and weapon models:** procedural bow, rifle, sidearm, back quiver and spare-arrow details.
- **Mobile HUD:** WEAPON cycles through the four options; ATTACK uses the selected equipment.
- **Inventory:** starter arrows and energy cells persist through the existing save system. Arrow bundles and cell crates near Explorer Camp add ammunition.
- **Rewards:** disabling a Rogue Surveyor awards credits.

## Protection rules

Combat targets are explicitly placed in the `combat_hostiles` group. In this milestone that group contains Rogue Surveyor robots only. Wildlife, companion characters and other environmental actors are not valid attack targets. This keeps the equipment focused on protecting the expedition and disabling hostile machines.

## Controls

On the mobile HUD:
1. Tap **WEAPON** to cycle: PUNCH → BOW → STUN RIFLE → STUN SIDEARM.
2. Tap **ATTACK** to use the selected option.
3. Collect the ARROW BUNDLE and STUN RIFLE CELL CRATE markers at Explorer Camp to replenish ammunition.
4. Use INVENTORY to inspect the remaining counts.

## Implementation and current limitations

The player remains a Godot `CharacterBody3D`. The arrow currently uses a tuned lightweight projectile update rather than a fully simulated `RigidBody3D`; hits are checked along each travelled segment so a fast arrow is less likely to skip over a small target. The firearms use a forward target scan over the hostile group and are implemented as non-lethal stun weapons. They do not yet use physical bullet bodies, occlusion-aware raycasts, reload animations, recoil animation, audio, or weapon attachments from a production character skeleton.

The visible weapon meshes are first-pass procedural blockout models. They are functional, but **not yet the final realistic 3D assets**. The next art stage is to replace these meshes with optimized, license-cleared GLB models, authored PBR materials, proper grips/holsters/quiver attachment points, and a rigged character hand pose. Do not treat the current primitives as the final realism target.

## Automated combat test

`tests/combat_smoke_test.gd` starts the 3D world and checks:
- bow fires, reduces robot health, and consumes one arrow;
- stun rifle hits and applies damage;
- stun sidearm hits and consumes its shared cell supply;
- punch connects at close range and applies damage.

The GitHub Actions workflow runs this test after project import, main-menu startup and 3D-world startup. Automated headless success does not replace an actual Android visual and touch-control playtest.

## Research notes

- Godot 4.3 documents `Area3D` as a region for detecting overlapping physics bodies and areas. It remains a possible next step for more complete hitboxes and interactions.
- Godot 4.3 documents `RigidBody3D` as a physics-simulated body moved through forces and impulses. The arrow prototype is currently a simpler custom projectile to keep its trajectory and test repeatable.
- Godot's AnimationTree documentation explains that it blends animations stored in an AnimationPlayer. The current character is pivot-based rather than skeletal, so the next major realism stage should import a rigged GLB and use a proper animation library/state machine.
- Poly Haven confirms its models, textures and HDRIs are CC0. It is a useful source for the game's environment materials and general 3D assets, but this milestone has not imported any weapon model from it.
- A searched Kenney Mini Forest bow listing is described as CC0 but contains only an 80-triangle low-poly bow, so it is not being presented as a realistic hero weapon asset.

## References checked

- Godot 4.3 Area3D: https://docs.godotengine.org/en/4.3/classes/class_area3d.html
- Godot 4.3 RigidBody3D: https://docs.godotengine.org/en/4.3/classes/class_rigidbody3d.html
- Godot AnimationTree: https://docs.godotengine.org/en/stable/tutorials/animation/animation_tree.html
- Godot 4.3 touch input: https://docs.godotengine.org/en/4.3/classes/class_inputeventscreentouch.html
- Poly Haven license: https://polyhaven.com/en/license
- Kenney Mini Forest bow listing: https://flockbay.com/assets/weapon-bow/
