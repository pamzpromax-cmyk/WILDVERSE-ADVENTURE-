# Third-party notices

## Godot Engine

Wildverse Adventure is built with Godot Engine 4.8.

Godot Engine is distributed under the MIT License. The Godot Engine licence permits use, modification and commercial redistribution, provided the copyright and permission notices are included with redistributed copies or substantial portions of the engine.

Copyright (c) 2014-present Godot Engine contributors.
Copyright (c) 2007-2014 Juan Linietsky, Ariel Manzur.

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

Source: https://godotengine.org/license/

## Third-party 3D assets

The reproducible asset pipeline in `scripts/fetch_mobile_assets.sh` downloads the runtime GLB models before Godot imports or exports the game. The downloaded models are included in the Android APK, so the installed game renders them locally and does not need a network connection for these assets.

- **Mint:** the realistic static White Horse, African elephant, lion, giraffe, zebra, hippopotamus, crocodile, monkey and Cape buffalo models. Mint publishes the identified models under CC0 1.0 Universal. The White Horse GLB used here is the static mesh; its separate animated download is not part of this bundle. Source pages/catalogues: https://mint.gg/free-3d-models/white-horse, https://mint.gg/free-3d-models/collection/safari-and-savanna-animals and https://mint.gg/free-3d-models/collection/elephants-rhinos-giraffes.
- **Tevy:** pickup truck, speedboat, light aircraft, frontier buildings, saloon, town hall, NPC models, roe deer, red fox, sheep, baobab, umbrella acacia and mangrove models. Tevy states that its assets are CC0 1.0. Source catalogue and licence: https://tevy.dev/.

Source URLs, exact runtime filenames and in-game uses are listed in `assets/3D_ASSET_SOURCES.md` and `assets/ASSET_REGISTER.csv`. Only assets fetched by the current pipeline are included in the runtime set; other register rows remain candidates and are not represented as bundled assets.

The CI asset smoke test checks that the fetched GLBs import as scenes, contain meshes and are instanced in the world. A successful CI import is not the same as physical Android-device validation.

## Android build

The checked-in Android workflow creates a debug-signed arm64 APK using a temporary CI debug key. This is suitable for development installation and testing, not a production Google Play release. A production release needs a separately managed release keystore and release signing.

## Godot bundled components

Third-party components bundled in Godot Engine have separate notices; see https://godotengine.org/license/ and https://docs.godotengine.org/en/stable/about/complying_with_licenses.html.
