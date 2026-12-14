#!/bin/bash
# Builds the demo's cores for macOS (arm64 + x86_64) into the demo's included files. Run it on the Mac.
set -e
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
export PATH="$HOME/tools/bin:$HOME/tools/cmake-4.5.1-macos-universal/CMake.app/Contents/bin:$PATH"
for c in testcore sameboy; do
  if [ $c = sameboy ] && [ ! -d "$ROOT/cores/sameboy/SameBoy" ]; then echo "no SameBoy sources (cores/sameboy/get_sources.sh)"; continue; fi
  B="$ROOT/cores/$c/build_mac"
  cmake -S "$ROOT/cores/$c" -B "$B" -G Ninja -DCMAKE_BUILD_TYPE=Release "-DCMAKE_OSX_ARCHITECTURES=arm64;x86_64" \
    -DCMAKE_OSX_DEPLOYMENT_TARGET=11.0 "-DCORE_OUT=$ROOT/source/GMLibretro_gml/datafiles/cores" > "$B.log" 2>&1 || { tail -20 "$B.log"; exit 1; }
  cmake --build "$B" >> "$B.log" 2>&1 || { grep -E "error" "$B.log" | head -20; exit 1; }
  grep -E "warning:" "$B.log" | head || true
done
lipo -info "$ROOT"/source/GMLibretro_gml/datafiles/cores/*.dylib
