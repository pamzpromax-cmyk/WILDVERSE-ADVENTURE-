# 3D asset production and import

Keep authored and licensed assets in this structure:

- `models/characters/` — playable explorers, companions, Professor Kato, opponents.
- `models/animals/` — separate rigged species models.
- `models/vehicles/` — jeep, gyro-plane and rescue boat.
- `models/environment/` — trees, rocks, buildings, lab, bridges, vegetation.
- `materials/` — reusable Godot materials and shaders.
- `textures/terrain/` — ground, rock, snow, sand and river-bank PBR sets.
- `textures/characters/` — character albedo, normal, roughness and other maps.
- `textures/animals/` — animal texture sets.
- `hdris/` — licensed lighting and sky environments.
- `audio/` — original or licensed sound effects, ambience, music and voices.

## Preferred delivery format

Use Godot-compatible glTF 2.0. Binary `.glb` is preferred for a complete model and its materials in one file. Include named skeletons and animation clips for characters and animals. Use simple collision shapes separate from high-detail render meshes.

## Candidate free libraries

- Poly Haven: https://polyhaven.com/ — its models, textures and HDRIs are released under CC0. Check each asset page and keep a copy of its license/source details.
- Stuffin3D: https://stuffin3d.com/free-nature-3d-models — advertises GLB nature assets under CC0; inspect the individual file's geometry and texture quality before choosing it.

Do not download a whole library into the game. Select only assets that match the art direction, mobile performance budget and intended scale. Do not use an asset until its exact license and source have been recorded. For non-CC0 sources, preserve the required attribution and terms.

## Asset register

Every imported asset must be recorded with:
- project path and source URL;
- creator/author;
- exact license and any attribution requirement;
- file format and file size;
- polygon/texture budget;
- intended LODs and collision type;
- whether it has been imported and visually tested in Godot.

## Import acceptance checklist

- Opens in Godot 4.8 without import errors.
- Correct real-world scale and forward/up orientation.
- Materials render correctly in the selected project renderer.
- Textures are packed or linked correctly; no missing external paths.
- Character/animal skeleton and animation names are stable.
- Collision meshes are simple and separate from detailed render meshes.
- LOD transitions look acceptable at near, middle and far camera distances.
- Runs at an acceptable frame rate on the target Android device.
- Source and license details are recorded before merging into the main branch.
