The demo's libretro cores for Windows, macOS and Linux:

    testcore_libretro.dll / .dylib / .so     GMLibretro's test core (MIT)
    sameboy_libretro.dll / .dylib / .so      SameBoy, Game Boy and Game Boy Color (Expat / MIT, THIRD_PARTY_NOTICES.md)
    tic80_libretro.dll / .dylib / .so        TIC-80 (MIT, parts under other licences: tic80_licences.txt); Windows, macOS and Linux

To build them again: cores/tic80/README.md for TIC-80. For the others: cores/sameboy/get_sources.sh first, then tools/windows/build.ps1, tools/mac/build_cores.sh or
tools/linux/build.sh. Android's and iOS' are in the extension GMLibretroDemoCores.
