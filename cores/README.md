# The demo's cores

Built copies are in the repository, so the demo runs straight after the download. This folder is for building them again.

| Folder | What | Licence |
|---|---|---|
| `testcore/` | GMLibretro's test core: no emulator, everything it makes follows a formula | MIT |
| `sameboy/` | builds [SameBoy](https://github.com/libretro/SameBoy) (Game Boy, Game Boy Color) without its makefile | SameBoy: Expat (MIT) |
| `tic80/` | builds [TIC-80](https://github.com/nesbox/TIC-80) for Windows, macOS and Linux, and holds the demo's own small games for it ([more](tic80/README.md)) | MIT, one part LGPL 2.1 or later |

```bash
bash cores/sameboy/get_sources.sh          # downloads SameBoy at the tested commit (not kept in this repository)
```

Then `tools/windows/build.ps1`, `tools/mac/build_cores.sh` or `tools/windows/build_android.ps1`. The libraries go to
`source/GMLibretro_gml/datafiles/cores/`, and Android's to the extension `GMLibretroDemoCores`.

## A core of your own

A small game written in C, C++, Rust... can be a core: `testcore.cpp` shows all of the interface in one file. A new core
needs a `CMakeLists.txt` like `testcore`'s; `core_library.cmake` gives the library its name for each platform, strips it
and copies it.
