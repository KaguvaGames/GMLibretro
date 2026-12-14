# Platforms: where cores go and what each system allows

`libretro_core_file_name("sameboy")` (in GMLibretro_Tools) gives the right name for the platform it runs on.

| Platform | Core file | Where it goes | The same core twice |
|---|---|---|---|
| Windows x64 | `sameboy_libretro.dll` | Included Files (`cores/`), or a full path | loaded from a copy in the Temp directory |
| macOS | `sameboy_libretro.dylib`, x86_64 + arm64 | Included Files (`cores/`), or a full path | loaded from a copy in the Temp directory |
| Linux x64 | `sameboy_libretro.so` | Included Files (`cores/`), or a full path | loaded from a copy in the Temp directory |
| Android | `libsameboy_libretro_android.so`, one per CPU type | the app's native libraries: `AndroidSource/libs/<abi>/` of any extension | the linker loads it again (`ANDROID_DLEXT_FORCE_LOAD`) |
| iOS | `sameboy_libretro.framework` | embedded in the app, signed with it | no |
| HTML5 | not supported | | |

Use the core built for the CPU the game runs on: 64-bit on Windows, arm64-v8a on almost every phone.

## Windows

- Keep only the `.dll` of a core in the Windows build: in the Included File's properties, tick Windows alone (the demo
  does this for each library).
- libretro's own builds are not signed. SmartScreen judges your installer, not the cores in it, but Windows' Smart App
  Control can refuse an unsigned DLL: sign the cores you ship along with your game.
- If a core needs other DLLs, put them beside it: they are looked up there first.

## macOS

- Ship one file with both CPU types. `lipo -create x86_64.dylib arm64.dylib -output core.dylib` joins two.
- For a notarised game every library in the app has to be signed with your certificate:
  `codesign --force --options runtime --timestamp -s "Developer ID Application: ..." core.dylib`, before the app itself.
- With the hardened runtime, *library validation* only loads libraries signed by you or by Apple. Cores that a player
  adds need the entitlement `com.apple.security.cs.disable-library-validation`. Cores that make machine code while they
  run (PSP, N64, Dreamcast...) also need `com.apple.security.cs.allow-jit`.
- The Mac App Store does not allow either for code from outside the app: ship the cores inside, signed.
- Loading the same core a second time uses a copy of the file in the save area. A copy keeps its signature, so this
  works with library validation too.

## Linux

- Build cores on the oldest distribution you want to support: a library built on a newer one doesn't load on an older one.
- Keep the names of core files in lower case, as libretro does: GameMaker's `file_exists` did not find an included file
  with capitals in its name on Linux.

## Android

- Ship a core as a native library of the APK, the way that works on every Android version and that Google Play allows: put `lib<name>_libretro_android.so` into
  `AndroidSource/libs/arm64-v8a/` (and `x86_64` for emulators, `armeabi-v7a` for old phones) of an extension, as
  `extensions/GMLibretroDemoCores` does, and load it by its bare name.
- Keep the CPU types of the cores the same as those ticked in the Android options: an extension's libraries go into the APK
  for every type, even one that the game itself is not built for.
- Google Play does not allow an app to download native code from anywhere but Play itself.
- Play needs libraries that work with 16 KB memory pages. Check with
  `llvm-readelf -lW core.so | grep LOAD`: the last column must be `0x4000`. Build with `-Wl,-z,max-page-size=16384`.
- Included Files are inside the APK, where a core can't open them. `libretro_content_load_any` loads a game through a
  buffer; when a core insists on a real file, GMLibretro writes one into the Temp directory for it.
- Stop the sound when the app goes to the background: `libretro_audio_suspend(true)`, and `false` when it returns
  (`os_is_paused()`).

## iOS

What Apple allows decides how cores work here:

- **No code from outside the app.** An iOS app can only load libraries that are inside it and signed with it (App Review
  Guideline 2.5.2, and the system enforces it). A player can't add cores, and a game can't download them. Every core has
  to be in your app as an embedded framework: `Frameworks/sameboy_libretro.framework/sameboy_libretro`.
  `libretro_core_load("sameboy_libretro")` looks there.
- **No JIT.** Apps can't create machine code while they run, so cores that depend on a recompiler (PSP, N64, Dreamcast,
  GameCube, most fast PlayStation cores) are unusable or very slow. Cores that only interpret (Game Boy, NES, SNES, Mega
  Drive, GBA, 2D arcade) are fine. GMLibretro tells the core so when it asks.
- **Emulators are allowed in the App Store** since 2024 (Guideline 4.7, retro game consoles). You answer for every game
  the app offers: you need the rights to them, and the age rating has to cover them.
- **The licence matters more here.** GPL cores are a problem in the App Store: Apple's terms add restrictions the GPL
  forbids (VLC was removed for this in 2011). Use MIT, BSD, zlib or MPL cores, or ask the authors.
- A core is loaded once: the system gives the same library back for the same file, and a copy is not signed as part of
  the app. The second `libretro_core_load` of one core returns `LoadFailed`. To run two, embed the framework twice under
  two names.

Adding a core on iOS: build it as a framework for `arm64` (set its `CFBundleIdentifier`, and an install name of
`@rpath/<name>.framework/<name>`), and add it to an extension's *iOS third party frameworks* with **Embed** set, or to the
Xcode project under *Embed & Sign*.

`tools/mac/build_ios_cores.sh` does this for the demo's cores and shows the trick of one core under two names (`sameboy` and `sameboy2`).

State of this platform: run on an iPhone 13 (iOS 27.2.1) on 2026-12-12 with both demo cores embedded. See the status table in the README.

## HTML5

Not supported. Browsers can't load native libraries: each core would need its own WebAssembly build with its own
JavaScript glue. EmulatorJS does this, outside GameMaker.

## Hardware rendering

Cores that draw with the GPU (N64, PSP, Dreamcast, GameCube, the `_hw` variants) ask for an OpenGL, Vulkan or Direct3D
context. GMLibretro says no: it sends the event `HardwareRefused`, and the game is refused with that reason. Many of
these cores have an option to draw in software; set it before starting the game, for example
`libretro_option_set_value(core, "beetle_psx_hw_renderer", "software")`.
