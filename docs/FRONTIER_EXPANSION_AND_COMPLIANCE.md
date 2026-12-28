# Frontier expansion, asset pipeline and platform compliance

## Current expansion

This branch expands the playable world from a 280 m to a 480 m terrain span and raises the terrain grid from 64 to 96 steps. It adds six town houses, a saloon, a ranch and stable, a canyon outpost, a delta fishery and jetty, additional patrols, and a larger set of discoverable frontier locations.

The player can select the jeep, horse, rescue boat or gyroplane through the shared rideable-transport control. The mobile HUD provides forward/reverse/steering through the D-pad, horse gallop through SPRINT, horse jump through JUMP, and plane climb/descent through dedicated hold controls.

The field knife is added to the existing PUNCH → BOW → STUN RIFLE → STUN SIDEARM → FIELD KNIFE equipment cycle. The knife is a short-range, no-ammunition defence option. Combat remains restricted to Rogue Surveyor machines.

Progression now records transport use, trades, hostile machine disables, friendship progress and field activity. Ten named badges are persistent. The mission journal has 15 additional region-based campaigns and a repeatable contract that awards credits for every five new field activities. This creates an open-ended activity loop; it does not claim that every future world region or mission has already been built.

## Important visual status

The horse, houses, saloon, boat and plane added in this pass are procedural geometry and are **not the final realistic 3D assets**. The purpose of this stage is to establish movement, boarding, camera switching, interactions, progression and store structure before replacing placeholders with production assets.

### Horse asset candidate checked

**Warhorse Lite by Literock Studios** is a strong candidate for replacing the procedural horse:

- 9,938 triangles, a rigged horse, 2K PBR textures and an embedded GLB.
- Four animation clips: idle, walk, canter and rear.
- Includes a rider saddle_socket and stirrup bones, which fit a mount-and-rider setup.
- The author states free commercial use is permitted, with no royalties, but the asset itself may not be re-uploaded or resold.
- It is free/name-your-own-price, currently offered as a 23 MB ZIP.

Source and licence: https://literock-studios.itch.io/warhorse-lite

This ZIP has not been imported into the project in this branch. When it is imported, keep the creator's licence notice/provenance in the asset register, extract only the permitted runtime GLB and required resource files, add a rider attachment to the saddle socket, and test the rig/animations in Godot 4.3. The current horse model remains a functional placeholder until that work is completed.

### Transport and vehicle asset candidates checked

The following CC0 candidates are appropriate for later mobile GLB import after download, file-size/LOD inspection and in-engine testing:

- Tevy rowing boat: https://tevy.dev/models/rowboat/ — CC0 model with multiple LOD levels.
- Tevy speedboat: https://tevy.dev/models/speedboat/ — CC0 model with LOD levels.
- Tevy light helicopter: https://tevy.dev/models/helicopter/ — CC0 model with reduced LODs.
- Tevy crew-cab pickup: https://tevy.dev/models/crew-cab-pickup/ — CC0 model with lower LODs.
- Tevy family estate and performance car catalogues are also candidates, subject to choosing the mobile LOD rather than the high-detail source mesh.

No Tevy GLB files are included in this branch yet. These are researched candidates, not claims of completed import. Each purchased/free asset must be checked from its own source licence and tracked in assets/ASSET_REGISTER.csv.

Godot can automatically generate and use mesh LOD for imported 3D scenes, including glTF, but generated LODs should be inspected—especially on skinned meshes. For Android, select reduced LODs, check texture memory, collision complexity and draw calls, and compare both close-up and normal gameplay-distance views.

## West Gunfighter reference

The horse experience uses the high-level design cues from West Gunfighter: free-roaming third-person horseback travel, different horse choices, missions and rewards, and a saloon/social hub. This project must use original characters, models, animation, dialogue, level design and code; it does not copy proprietary assets or source code from that game.

Reference: https://play.google.com/store/apps/details?id=com.cg.cowboy

## Godot engine and GDScript terms

Godot Engine is distributed under the permissive MIT licence. Commercial use, modification and distribution are permitted. If a Godot Engine binary is distributed with the game, the Godot copyright and licence statement must accompany the distribution. See:

- https://godotengine.org/license/
- https://docs.godotengine.org/en/stable/about/complying_with_licenses.html
- https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/static_typing.html
- https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/warning_system.html

GDScript is the native language made for Godot. The current project uses Godot 4.3, so each script must use APIs available in 4.3 rather than copying properties from newer documentation. Static type annotations, explicit return types, the editor parser and warning checks are used to reduce accidental type/API errors. Scene startup tests alone are insufficient for new systems; behaviour tests are also required.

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

- Godot 4.3 resource import and parser check.
- Main menu and 3D world startup.
- Combat smoke test including the knife and ammo consumption.
- Frontier smoke test for the four rideable transports, store loading, credits purchase, badge unlocks, relationship progress and repeatable contracts.
- Visual Android review of boarding/exiting all transports, horse rider alignment, plane take-off/landing, boat water placement, touch controls and frame-rate. Headless CI does not establish final graphics quality or Android performance.
