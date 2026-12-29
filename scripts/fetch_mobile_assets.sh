#!/usr/bin/env bash
set -euo pipefail

# Fetch pinned CC0 glTF assets for the offline Android build.
# The APK bundles the downloaded models; no run-time network access is required.
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MODEL_DIR="$ROOT_DIR/assets/models"
mkdir -p "$MODEL_DIR"

download_model() {
  local filename="$1"
  local url="$2"
  local destination="$MODEL_DIR/$filename"
  echo "Fetching $filename"
  curl --fail --location --silent --show-error --retry 4 --retry-delay 2 \
    --connect-timeout 20 --max-time 180 "$url" -o "$destination"
  local magic
  magic="$(head -c 4 "$destination" || true)"
  if [[ "$magic" != "glTF" ]]; then
    echo "Invalid GLB file: $filename" >&2
    rm -f "$destination"
    exit 1
  fi

  # Godot 4.3 cannot import EXT_meshopt_compression or KHR_mesh_quantization.
  # Decode the meshopt streams, then convert quantized attributes back to
  # standard float attributes while preserving meshes, transforms and textures.
  local unpacked="$destination.unpacked.glb"
  local standard="$destination.godot.glb"
  gltf-transform copy "$destination" "$unpacked"
  gltf-transform dequantize "$unpacked" "$standard"
  local converted_magic
  converted_magic="$(head -c 4 "$standard" || true)"
  if [[ "$converted_magic" != "glTF" ]]; then
    echo "Godot-compatible conversion failed: $filename" >&2
    rm -f "$destination" "$unpacked" "$standard"
    exit 1
  fi
  mv "$standard" "$destination"
  rm -f "$unpacked"
  echo "Verified standard GLB $filename ($(stat -c%s "$destination") bytes)"
}

# Animated Quaternius horse GLB, hosted by GraySoft; CC0 1.0.
download_model "trail_horse.glb" "https://mint.gg/free-3d-models/download/white-horse.glb"

# Vehicles: lower polygon LODs chosen for mobile hardware.
download_model "pickup_truck_lod1.glb" "https://tevy.dev/models/pickup-truck/v1/lod1.glb"
download_model "speedboat_lod1.glb" "https://tevy.dev/models/speedboat/v1/lod1.glb"
download_model "light_aircraft_lod1.glb" "https://tevy.dev/models/light-aircraft/v1/lod1.glb"

# African flagship wildlife. These are CC0 Mint originals with embedded PBR textures.
download_model "african_elephant.glb" "https://mint.gg/free-3d-models/download/african-elephant.glb"
download_model "african_lion.glb" "https://mint.gg/free-3d-models/download/african-lion.glb"
download_model "giraffe.glb" "https://mint.gg/free-3d-models/download/giraffe.glb"
download_model "zebra.glb" "https://mint.gg/free-3d-models/download/zebra.glb"
download_model "hippopotamus.glb" "https://mint.gg/free-3d-models/download/hippopotamus.glb"

# Additional safari and delta wildlife, plus the frontier town interiors.
download_model "crocodile.glb" "https://mint.gg/free-3d-models/download/crocodile.glb"
download_model "monkey.glb" "https://mint.gg/free-3d-models/download/monkey.glb"
download_model "cape_buffalo.glb" "https://mint.gg/free-3d-models/download/cape-buffalo.glb"
download_model "frontier_saloon_lod1.glb" "https://tevy.dev/models/frontier-saloon/v1/lod1.glb"
download_model "town_hall_lod2.glb" "https://tevy.dev/models/town-hall/v1/lod2.glb"

# Regional architecture.
download_model "village_house_lod1.glb" "https://tevy.dev/models/village-house/v2/lod1.glb"
download_model "adobe_house_lod1.glb" "https://tevy.dev/models/adobe-house/v1/lod1.glb"
download_model "boathouse_lod1.glb" "https://tevy.dev/models/boathouse/v2/lod1.glb"

# Rigged, animated inhabitants and wildlife.
download_model "casual_walker_lod1.glb" "https://tevy.dev/models/casual-walker/v1/lod1.glb"
download_model "hiker_lod1.glb" "https://tevy.dev/models/hiker/v1/lod1.glb"
download_model "road_worker_lod1.glb" "https://tevy.dev/models/road-worker/v1/lod1.glb"
download_model "roe_deer_lod1.glb" "https://tevy.dev/models/roe-deer/v1/lod1.glb"
download_model "red_fox_lod1.glb" "https://tevy.dev/models/red-fox/v1/lod1.glb"
download_model "sheep_lod1.glb" "https://tevy.dev/models/sheep/v1/lod1.glb"

# Landmark vegetation selected for the Savannah Basin and Mangrove Delta.
download_model "baobab_tree_lod2.glb" "https://tevy.dev/models/baobab-tree/v1/lod2.glb"
download_model "umbrella_acacia_lod2.glb" "https://tevy.dev/models/umbrella-acacia/v1/lod2.glb"
download_model "mangrove_tree_lod2.glb" "https://tevy.dev/models/mangrove-tree/v1/lod2.glb"
download_model "tree_fern_lod2.glb" "https://tevy.dev/models/tree-fern/v1/lod2.glb"
download_model "olive_tree_lod2.glb" "https://tevy.dev/models/olive-tree/v1/lod2.glb"
download_model "mountain_ridge_lod2.glb" "https://tevy.dev/models/mountain-ridge/v1/lod2.glb"
download_model "mountain_peak_lod2.glb" "https://tevy.dev/models/mountain-peak/v1/lod2.glb"
download_model "granite_boulder_lod2.glb" "https://tevy.dev/models/granite-boulder/v1/lod2.glb"
download_model "limestone_boulder_large_lod2.glb" "https://tevy.dev/models/limestone-boulder-large/v1/lod2.glb"

echo "All pinned CC0 mobile models downloaded successfully."
