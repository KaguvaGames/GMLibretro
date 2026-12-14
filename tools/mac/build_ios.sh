#!/bin/bash
# Builds GMLibretro's iOS xcframework (device arm64, simulator arm64 + x86_64; needs Xcode) and checks what is inside.
#     bash tools/mac/build_ios.sh
set -e
cd "$(dirname "$0")/../../source/GMLibretro_gml/extensions/GMLibretro/source"
export PATH="$HOME/tools/bin:$PATH"
cmake --preset ios-xcframework-native-release > /tmp/gmlibretro_ios.log 2>&1 || { tail -30 /tmp/gmlibretro_ios.log; exit 1; }
cmake --build out/build/ios-xcframework-native-release --config Release --target package_ios_xcframework >> /tmp/gmlibretro_ios.log 2>&1 || { grep -E "error|FAILED" /tmp/gmlibretro_ios.log | head -30; tail -15 /tmp/gmlibretro_ios.log; exit 1; }
grep -E "warning:" /tmp/gmlibretro_ios.log | sort -u | head
find .. -name '*.xcframework' -maxdepth 4 | while read -r x; do
    echo "$x"
    find "$x" -type f \( -name '*.a' -o -name 'GMLibretro' \) | while read -r l; do
        echo "  $l: $(lipo -archs "$l"), $(nm -U "$l" 2>/dev/null | grep -c 'libretro_') libretro_ symbols, $(nm -U "$l" 2>/dev/null | grep -c 'ma_device_init') ma_device_init"
    done
done
