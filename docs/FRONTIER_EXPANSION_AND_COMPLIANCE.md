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

### Verified vehicle and building candidates (not yet imported)

The source pages below identify CC0 1.0 glTF/GLB models and publish their LOD triangle counts. They are technically promising candidates, not models already in the repository. Their source pages and LOD data were rechecked on 28 December 2026.

- **Boats:** [Tevy Rowing Boat](https://tevy.dev/models/rowboat/) (5,344 / 2,064 / 722 triangles, LOD0/1/2) and [Tevy Speedboat](https://tevy.dev/models/speedboat/) (15,785 / 7,941 / 3,261).
- **Aircraft:** [Tevy Light Aircraft](https://tevy.dev/models/light-aircraft/) (40,064 / 15,942 / 4,450), a four-seat high-wing aircraft with moving control surfaces and propeller; and [Tevy Light Helicopter](https://tevy.dev/models/light-helicopter/) (71,420 / 21,926 / 3,912). The light aircraft is a possible replacement for the current procedural gyroplane, subject to a handling and seat-layout review.
- **Vehicles:** [Crew-Cab Pickup](https://tevy.dev/models/pickup-truck/) (43,964 / 11,702 / 3,903), [Classic Coupe](https://tevy.dev/models/classic-coupe/) (56,130 / 15,051 / 5,153), [Muscle Car](https://tevy.dev/models/muscle-car/) (54,908 / 14,135 / 4,939), [Family Estate Car](https://tevy.dev/models/estate-car/) (44,776 / 10,330 / 3,560), [SUV](https://tevy.dev/models/suv/) (44,605 / 10,902 / 3,581), and [Supercar](https://tevy.dev/models/supercar/) (159,952 / 44,632 / 5,432).
- **Houses:** [Adobe House](https://tevy.dev/models/adobe-house/) (16,215 / 6,543 / 1,985) and [Two-Storey Wooden House](https://tevy.dev/models/village-house/) (10,098 / 5,500 / 1,600).

All listed Tevy models are marked CC0 1.0 on their source pages. The horse candidate is different: [Warhorse Lite](https://literock-studios.itch.io/warhorse-lite) is free for commercial use with no royalties, but the asset itself may not be re-uploaded or resold. The horse package is a 23 MB ZIP with a rigged 9,938-triangle model, 2K PBR textures, four clips, a saddle socket and stirrup bones.

No model binary from these sources has been imported into this branch. The previous asset register contained a duplicate header and incorrect helicopter/pickup slugs; those records are corrected in this update. Keep each candidate marked as not imported and not Android-tested until its binary is actually added, opened in Godot 4.3, inspected and played on a target phone.

For low-memory Android targets, start integration tests with LOD1 for near-range vehicles/buildings and LOD2 for distant instances. For the horse and any skinned model, test animation deformation and rider/socket alignment before accepting LODs. Build simple collision shapes separately from the detailed visible mesh. Confirm texture memory, draw calls, frame-time and device thermals before populating the full world. These published LOD counts are not proof of in-game performance.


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
