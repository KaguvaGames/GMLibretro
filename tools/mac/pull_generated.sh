#!/bin/bash
# Copies what extgen generated on the Mac (and the Mac/iOS binaries) back into this repo.
# Run it after every extgen run, before the next sync_to_mac.sh / sync_to_windowspc.sh: those send this repo's
# GMLibretro.yy, which must be the one extgen patched.
set -e
cd "$(dirname "$0")/../../.."
E=GMLibretro/source/GMLibretro_gml/extensions/GMLibretro
ssh macmini "cd ~/Github && tar cf - GMLibretro/docs GMLibretro/source/GMLibretro_gml/scripts/GMLibretro_API GMLibretro/source/GMLibretro_gml/scripts/ExtensionCore_api \
  $E/GMLibretro.yy $E/injections $E/AndroidSource/Java $E/source/code_gen $E/source/cmake $E/source/CMakeLists.txt \
  $E/source/CMakePresets.json $E/source/extgen.schema.json $E/source/src/native/GMLibretro_native.h \
  \$(ls -d $E/libGMLibretro.dylib $E/iOSSourceFromMac 2>/dev/null)" | tar xf -
# extgen empties the "final" function: every core has to be unloaded when the game ends
sed -i 's/"final": "",/"final": "libretro_destroy_all",/' $E/GMLibretro.yy
grep -q '"final": "libretro_destroy_all"' $E/GMLibretro.yy || { echo "the final function is missing in GMLibretro.yy"; exit 1; }
