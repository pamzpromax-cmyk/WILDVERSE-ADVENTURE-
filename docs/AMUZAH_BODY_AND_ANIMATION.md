# Amuzah Promax — body and animation milestone

## Body proportions
- Add a defined waist/pelvis and neck to separate the main body masses.
- Broaden the chest and shoulders to improve the hero silhouette.
- Build left and right arms and legs as independent pivot hierarchies.
- Separate upper/lower arms and upper/lower legs, with hands and boots attached to their limb pivots.

## Animation
- Swing legs from the hip pivots and arms from the shoulder pivots.
- Use opposing arm/leg phases for a clearer walk cycle.
- Increase cadence and stride for sprinting.
- Blend limb motion smoothly when movement starts or stops.
- Add a small step bounce, subtle idle sway/breathing, and a simple in-air pose.
- Preserve the existing simple animation path for camp companions.

## Limitations and checks
This is still a procedural prototype rather than a skinned character rig with motion-captured animation. In Godot, inspect the hero front/side/back, run and jump, and check for intersections between the vest, shoulder straps, arms, belt and boots. Confirm the companions still animate and verify Android performance.
