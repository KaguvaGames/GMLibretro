#!/bin/bash
# Builds the demo's cores as iOS frameworks (device arm64, simulator arm64 + x86_64) into the extension GMLibretroDemoCores:
# an iOS app can only load libraries that are inside it. Run it on a Mac with Xcode:  bash tools/mac/build_ios_cores.sh
set -eu
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
export PATH="$HOME/tools/bin:$HOME/tools/cmake-4.5.1-macos-universal/CMake.app/Contents/bin:$PATH"
OUT="${TMPDIR:-/tmp}/gmlibretro_ios_cores"; rm -rf "$OUT"; mkdir -p "$OUT"
DEST="$ROOT/source/GMLibretro_gml/extensions/GMLibretroDemoCores/iOSSourceFromMac"; mkdir -p "$DEST"
# iOS loads a library once: sameboy2 is the same core under another name, for the arcade's second Game Boy
for n in testcore sameboy sameboy2; do c=${n%2}
  if [ $c = sameboy ] && [ ! -d "$ROOT/cores/sameboy/SameBoy" ]; then echo "no SameBoy sources (cores/sameboy/get_sources.sh)"; continue; fi
  N=${n}_libretro; ARGS=()
  for s in "iphoneos iPhoneOS arm64" "iphonesimulator iPhoneSimulator arm64;x86_64"; do
    read -r SDK PLAT ARCHS <<< "$s"; B="$OUT/$n-$SDK"; F="$OUT/$SDK/$N.framework"
    cmake -S "$ROOT/cores/$c" -B "$B" -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_SYSTEM_NAME=iOS "-DCMAKE_OSX_SYSROOT=$SDK" \
      "-DCMAKE_OSX_ARCHITECTURES=$ARCHS" -DCMAKE_OSX_DEPLOYMENT_TARGET=15.0 "-DCORE_OUT=$B/out" > "$B.log" 2>&1 || { tail -20 "$B.log"; exit 1; }
    cmake --build "$B" >> "$B.log" 2>&1 || { grep -E "error" "$B.log" | head -20; exit 1; }
    mkdir -p "$F"; cp "$B/out/${c}_libretro.dylib" "$F/$N"; install_name_tool -id "@rpath/$N.framework/$N" "$F/$N" 2>/dev/null
    [ $c = sameboy ] && cp "$ROOT/cores/sameboy/SameBoy/LICENSE" "$F/"
    cat > "$F/Info.plist" <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleDevelopmentRegion</key><string>en</string>
<key>CFBundleExecutable</key><string>$N</string>
<key>CFBundleIdentifier</key><string>com.gamemaker.gmlibretro.$n</string>
<key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
<key>CFBundleName</key><string>$N</string>
<key>CFBundlePackageType</key><string>FMWK</string>
<key>CFBundleShortVersionString</key><string>1.0.0</string>
<key>CFBundleVersion</key><string>1</string>
<key>CFBundleSupportedPlatforms</key><array><string>$PLAT</string></array>
<key>MinimumOSVersion</key><string>15.0</string>
</dict></plist>
P
    plutil -convert binary1 "$F/Info.plist"; codesign -f -s - "$F" 2>/dev/null; lipo -info "$F/$N"
    ARGS+=(-framework "$F")
  done
  xcodebuild -create-xcframework "${ARGS[@]}" -output "$OUT/$N.xcframework" > /dev/null
  rm -f "$DEST/$N.zip"; (cd "$OUT" && zip -qry "$DEST/$N.zip" "$N.xcframework"); ls -la "$DEST/$N.zip"
done
