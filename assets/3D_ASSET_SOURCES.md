# Wildverse Adventure — mobile 3D asset sources

The build pipeline downloads these models into `assets/models/` before Godot imports the project. Tevy LOD models use Meshopt compression and KHR quantization, so the pipeline uses glTF Transform to decode and dequantize them into standard GLB for Godot 4.3. Once bundled into the APK, the game uses local GLBs and does not need a network connection to render these assets.

All Tevy and Mint models below are published under **CC0 1.0 Universal**. The additional Mint wildlife models are static meshes, so they use the existing animal controllers for roaming rather than bone-animated gaits. The imported LODs are chosen to reduce mobile polygon cost. Source pages publish model-level triangle counts and file formats; actual APK size and device performance still require Android device testing.

| File | In-game use | Source |
|---|---|---|
| `trail_horse.glb` | Rideable horse mesh | [Mint White Horse](https://mint.gg/free-3d-models/white-horse), CC0 1.0 |
| `african_elephant.glb` | African elephant replacement | [Mint African elephant](https://mint.gg/free-3d-models/african-elephant) |
| `african_lion.glb` | African lion replacement | [Mint African lion](https://mint.gg/free-3d-models/african-lion) |
| `giraffe.glb` | Giraffe replacement | [Mint giraffe](https://mint.gg/free-3d-models/giraffe) |
| `zebra.glb` | Plains zebra replacement | [Mint zebra](https://mint.gg/free-3d-models/zebra) |
| `hippopotamus.glb` | River hippopotamus replacement | [Mint hippopotamus](https://mint.gg/free-3d-models/hippopotamus) |
| `crocodile.glb` | Nile crocodile replacement | [Mint crocodile](https://mint.gg/free-3d-models/crocodile) |
| `monkey.glb` | Forest monkey replacement | [Mint monkey](https://mint.gg/free-3d-models/monkey) |
| `cape_buffalo.glb` | Savannah Cape buffalo replacement | [Mint Cape Buffalo](https://mint.gg/free-3d-models/cape-buffalo) |
| `frontier_saloon_lod1.glb` | Wildverse Town saloon and furnished interior | [Tevy Frontier Saloon](https://tevy.dev/models/frontier-saloon/) |
| `town_hall_lod2.glb` | Wildverse Town civic landmark | [Tevy Town Hall](https://tevy.dev/models/town-hall/) |
| `pickup_truck_lod1.glb` | Trail jeep replacement | [Tevy pickup truck](https://tevy.dev/models/pickup-truck/) |
| `speedboat_lod1.glb` | River rescue boat replacement | [Tevy speedboat](https://tevy.dev/models/speedboat/) |
| `light_aircraft_lod1.glb` | Light aircraft replacement | [Tevy light aircraft](https://tevy.dev/models/light-aircraft/) |
| `village_house_lod1.glb` | Sunrise Ranch house | [Tevy village house](https://tevy.dev/models/village-house/) |
| `adobe_house_lod1.glb` | Red Rock outpost house | [Tevy adobe house](https://tevy.dev/models/adobe-house/) |
| `boathouse_lod1.glb` | Mangrove Harbour boathouse | [Tevy boathouse](https://tevy.dev/models/boathouse/) |
| `casual_walker_lod1.glb` | Amani and general town NPCs | [Tevy casual walker](https://tevy.dev/models/casual-walker/) |
| `hiker_lod1.glb` | Naturalist and pilot NPCs | [Tevy hiker](https://tevy.dev/models/hiker/) |
| `road_worker_lod1.glb` | Mechanic / professor NPCs | [Tevy road worker](https://tevy.dev/models/road-worker/) |
| `roe_deer_lod1.glb` | Canopy wildlife | [Tevy roe deer](https://tevy.dev/models/roe-deer/) |
| `red_fox_lod1.glb` | Frontier wildlife | [Tevy red fox](https://tevy.dev/models/red-fox/) |
| `sheep_lod1.glb` | Ranch wildlife | [Tevy sheep](https://tevy.dev/models/sheep/) |
| `baobab_tree_lod2.glb` | Savannah landmark trees | [Tevy baobab tree](https://tevy.dev/models/baobab-tree/) |
| `umbrella_acacia_lod2.glb` | Savannah acacia trees | [Tevy umbrella acacia](https://tevy.dev/models/umbrella-acacia/) |
| `mangrove_tree_lod2.glb` | Delta mangrove trees | [Tevy mangrove tree](https://tevy.dev/models/mangrove-tree/) |

## Build and validation

Run `scripts/fetch_mobile_assets.sh` before opening the project in the editor or exporting an APK. The downloader verifies the GLB binary header and aborts on missing or invalid files. The GitHub Actions workflows perform this step before Godot's import phase.

The asset smoke test verifies every downloaded GLB is importable as a Godot scene, contains mesh nodes, and is actually instanced in the relevant world positions. It also checks that the saloon and town hall replacements, crocodile, monkey and Cape buffalo appear in the world. CI validates import and scene setup; it does not substitute for playtesting on physical Android devices.


## Forest canopy and understory additions

The central Emerald Canopy forest now uses imported textured CC0 tree meshes instead of the former sphere-canopy placeholder trees. Both are pinned LOD2 GLBs to keep the Android scene within a mobile-friendly polygon budget.

| In-game asset | Pinned source | Selected mobile LOD | License | Use |
|---|---|---:|---|---|
| Forest fern | [Tevy Tree Fern](https://tevy.dev/models/tree-fern) | LOD2, 1,590 triangles | CC0 1.0 | Tropical forest canopy and understory variation |
| Olive tree | [Tevy Olive Tree](https://tevy.dev/models/olive-tree) | LOD2, 1,062 triangles | CC0 1.0 | Broadleaf forest variation |

These assets are fetched by `scripts/fetch_mobile_assets.sh`, imported by Godot before packaging, and included in the offline Android APK. Procedural tree generation remains as a fallback if a model cannot be loaded.


## Mountain backdrops and natural rock scatter

The distant mountain silhouettes and scattered boulders now use actual CC0 terrain and rock GLBs rather than cylinders and sphere placeholders. The selected LOD2 models are sized for mobile rendering.

| In-game asset | Pinned source | Selected mobile LOD | License | Use |
|---|---|---:|---|---|
| Forested mountain ridge | [Tevy Mountain Ridge](https://tevy.dev/models/mountain-ridge) | LOD2, 3,000 triangles | CC0 1.0 | Distant mountain skyline |
| Alpine mountain peak | [Tevy Mountain Peak](https://tevy.dev/models/mountain-peak) | LOD2, 3,000 triangles | CC0 1.0 | Highland and snow-capped background |
| Granite boulder | [Tevy Granite Boulder](https://tevy.dev/models/granite-boulder) | LOD2, 350 triangles | CC0 1.0 | Forest and trail rock scatter |
| Large limestone boulder | [Tevy Large Limestone Boulder](https://tevy.dev/models/limestone-boulder-large) | LOD2, 474 triangles | CC0 1.0 | River and highland rock scatter |

The Android build bundles all four models offline. Procedural mountain and rock fallbacks remain available if a model fails to load.
