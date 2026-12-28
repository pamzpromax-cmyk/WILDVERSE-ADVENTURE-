# Amuzah Promax — face reference milestone

## What this change does

The Amuzah Promax player now has a dedicated face treatment instead of the generic explorer cap and blank sphere face. The procedural model adds a close-cropped dark hairstyle, fuller cheek forms, ears, brows, eyes, a shaped nose, and closed lips. The skin and feature palette is guided by the front-facing reference photo supplied in the conversation.

## Privacy

The supplied photograph is a private visual reference. It is **not** copied into this repository, committed as an image, embedded in a texture, or uploaded as a public asset. The game stores only hand-authored procedural geometry and material settings.

## Current accuracy limits

This is a first low-poly likeness pass, not a photogrammetry scan or a professionally sculpted 3D head. The photo-guided features approximate the visible front view. They do not yet reproduce exact facial topology, skin microdetail, or a reliable side profile. The head is not yet driven by a facial rig.

## Acceptance checks

1. Open the Godot project and select **Amuzah Promax** in character selection.
2. Start the 3D world and inspect the hero at close range from the front and both sides.
3. Confirm the close-cropped hairstyle is visible and there is no explorer cap on this character.
4. Confirm the other explorer profiles retain their existing appearance.
5. Check that the eyes, nose and mouth remain attached to the head while the character moves and animates.
6. Test on the target Android device for visual clarity and frame-rate impact.

A side-profile and a three-quarter reference image would improve the next sculpting pass, but this milestone does not require uploading either image to the public repository.
