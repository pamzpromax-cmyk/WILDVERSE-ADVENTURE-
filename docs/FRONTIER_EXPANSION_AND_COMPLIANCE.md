# Frontier expansion, asset pipeline and platform compliance

## Current expansion

This branch expands the playable world from a 280 m to a 480 m terrain span and raises the terrain grid from 64 to 96 steps. It adds six town houses, a saloon, a ranch and stable, a canyon outpost, a delta fishery and jetty, additional patrols, and a larger set of discoverable frontier locations.

The player can select the jeep, horse, rescue boat or gyroplane through the shared rideable-transport control. The mobile HUD provides forward/reverse/steering through the D-pad, horse gallop through SPRINT, horse jump through JUMP, and plane climb/descent through dedicated hold controls.

The field knife is added to the existing PUNCH → BOW → STUN RIFLE → STUN SIDEARM → FIELD KNIFE equipment cycle. The knife is a short-range, no-ammunition defence option. Combat remains restricted to Rogue Surveyor machines.

Progression now records transport use, trades, hostile machine disables, friendship progress and field activity. Ten named badges are persistent. The mission journal has 15 additional region-based campaigns and a repeatable contract that awards credits for every five new field activities. This creates an open-ended activity loop; it does not claim that every future world region or mission has already been built.

## Imported 3D assets and current visual status

The game uses a reproducible mobile asset pipeline in `scripts/fetch_mobile_assets.sh`. Before Godot import/export, it fetches 26 pinned GLB models and converts compressed/quantized Tevy models into standard GLB compatible with Godot 4.8. The models are bundled in the APK and loaded locally at runtime; the installed game does not fetch these assets over the network.

The current runtime set contains:
- **Horse:** Mint realistic White Horse static GLB (19,156 triangles). The file in the build does not contain a skeleton or locomotion clips; the existing horse controller provides scripted motion feedback. A rigged animated horse remains a future art upgrade.
- **Transport:** Tevy pickup truck, speedboat and light aircraft LOD1.
- **Buildings:** Tevy village house, adobe house, boathouse, frontier saloon and town hall LODs.
- **NPCs:** Tevy casual walker, hiker and road worker LOD1 rigged models.
- **Wildlife:** Tevy roe deer, red fox and sheep, plus Mint African elephant, lion, giraffe, zebra, hippopotamus, crocodile, monkey and Cape buffalo.
- **Vegetation:** Tevy baobab, umbrella acacia and mangrove tree LOD2 models.

The Tevy and Mint source pages identify the models as CC0 1.0. Runtime filenames, source URLs and uses are recorded in `assets/3D_ASSET_SOURCES.md` and `assets/ASSET_REGISTER.csv`.

### Godot 4.8 compatibility and asset validation

Tevy LOD files use Meshopt compression and KHR quantization. The asset-fetch script uses glTF Transform to decode and dequantize those files before Godot imports them. It checks each downloaded file's GLB binary header and stops the build if a file is missing or invalid.

The Godot smoke test checks that each of the 26 models imports as a PackedScene, contains MeshInstance3D nodes and is instanced in the expected world location. It also checks the imported player mesh, AnimationPlayer and weapon mount. CI import and scene tests establish asset loading and expected paths; they do not establish final visual quality on every Android GPU.

### Remaining visual and gameplay work

The imported assets replace selected model blockouts; they do not make the entire world finished or photorealistic. Terrain details, many environment props and structures, weapons, some character details, full animal locomotion, sound, music, effects and story content still need production iteration. Several imported wildlife models are static meshes whose existing controllers provide roaming/subtle movement rather than full skeletal locomotion.

Continue using simple collision shapes separate from detailed visible meshes. Keep mobile LODs appropriate to viewing distance, check draw calls and texture memory, and profile frame time and device thermals on the actual Android phone. CI can export a debug APK, but physical installation, touch-control testing, visual review and performance profiling remain outstanding.
 
## West Gunfighter reference

The horse experience uses the high-level design cues from West Gunfighter: free-roaming third-person horseback travel, different horse choices, missions and rewards, and a saloon/social hub. This project must use original characters, models, animation, dialogue, level design and code; it does not copy proprietary assets or source code from that game.

Reference: https://play.google.com/store/apps/details?id=com.cg.cowboy

## Godot engine and GDScript terms

Godot Engine is distributed under the permissive MIT licence. Commercial use, modification and distribution are permitted. If a Godot Engine binary is distributed with the game, the Godot copyright and licence statement must accompany the distribution. See:

- https://godotengine.org/license/
- https://docs.godotengine.org/en/stable/about/complying_with_licenses.html
- https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/static_typing.html
- https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/warning_system.html

GDScript is the native language made for Godot. The current project uses Godot 4.8, so each script must use APIs available in 4.8 rather than copying properties from newer documentation. Static type annotations, explicit return types, the editor parser and warning checks are used to reduce accidental type/API errors. Scene startup tests alone are insufficient for new systems; behaviour tests are also required.

Scripts in this project are newly written for Wildverse Adventure. The engine licence does not impose a restriction that would prevent writing the game's custom GDScript. The main technical risk is API/version correctness and runtime interaction, not a special script-writing prohibition.

## Mastercard and USD store policy

The current store has two distinct areas:

1. **In-game credit supplies:** active and purchased using earned game credits only.
2. **Premium USD catalogue:** proposed prices for horse breeds, saddles, off-road vehicles, rally cars, classic cars, sports cars, pickups, boats, aircraft, houses, interiors, and social-story packs. Buttons are disabled, and no card data is collected.

Google Play's payment policy says digital goods and features sold inside Play-distributed apps generally must use Google Play Billing unless a specific policy exception or enrolled programme applies. Google's published alternative-billing country list does not include Uganda:

- https://support.google.com/googleplay/android-developer/answer/9858738
- https://support.google.com/googleplay/answer/11174377

Flutterwave documents Mastercard support in Uganda but requires merchant verification and card-payment activation. International card payments require that international card acceptance is enabled. Pesapal also supports Mastercard in Uganda subject to business onboarding and a merchant agreement:

- https://flutterwave.com/ug/support/payment-methods/pay-with-card
- https://flutterwave.com/ug/support/my-account/onboarding-requirements-for-using-flutterwave-in-uganda
- https://www.pesapal.com/ug/business/faqs

A Mastercard in the customer's hand is not sufficient by itself: the game publisher needs a verified merchant account, a compliant checkout design, server-side payment verification, refund handling, fraud prevention and fulfilment logic. A third-party card gateway must not be linked from a Google Play build for in-app digital purchases unless the relevant Google policy explicitly allows that route. Therefore this branch does not integrate or activate Flutterwave/Pesapal checkout. Premium prices remain proposals only until a compliant billing integration and publisher merchant approval are in place.

## Social and date content

The town adds a non-explicit relationship system with Mira, an adult fictional character. Friendly conversations and optional picnic baskets add relationship points; reaching the threshold unlocks a picnic-date story beat. This is a story/progression feature, not an adult-content or real-world dating service.

## Required validation

- Godot 4.8 resource import and parser check.
- Main menu and 3D world startup.
- Combat smoke test including the knife and ammo consumption.
- Frontier smoke test for the four rideable transports, store loading, credits purchase, badge unlocks, relationship progress and repeatable contracts.
- Visual Android review of boarding/exiting all transports, horse rider alignment, plane take-off/landing, boat water placement, touch controls and frame-rate. Headless CI does not establish final graphics quality or Android performance.
