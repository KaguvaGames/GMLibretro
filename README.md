# GMLibretro

Run [libretro](https://www.libretro.com) cores inside a GameMaker game: emulators and small game engines built as
libraries, the same ones RetroArch uses. An arcade cabinet in your world can play a real game, on its own screen, with its
sound coming from where it stands. Every function starts with `libretro_`.

[![The arcade of the demo: eight machines, each running a real game](docs/arcade.jpg)](docs/arcade.mp4)

The film (30 s) is made of the demo itself: every screen in it is a game that runs at that moment. A program plays,
and the pictures were drawn one by one and joined at the right speed. The games: 8 Bit Panda by Bruno Oliveira (Apache 2.0),
Nibiruman:2080 by tasogare66 (MIT), Tobu Tobu Girl Deluxe by Tangram Games with music by potato-tan (CC BY 4.0), Paint Duel and
Night Train by Kaguva (MIT).

- Loads cores while the game runs (Windows, macOS, Linux, Android), up to 16 at once, also the same core several times,
  each with its own memory.
- Games from included files, the save area, full paths or **buffers**.
- Video in the three software pixel formats, to a surface or a buffer, copied only when the picture changed.
- Sound through its own output device, with volume, pan and steady timing, or through **GameMaker's audio** (emitters,
  effects, buses).
- Input from GML: 8 joypads, sticks and triggers, mouse, light gun, touch, keyboard. Rumble comes back.
- Save states and battery saves to buffers and files, the machine's memory (read a score, change the lives), the core's
  options with names and descriptions, cheats, discs, speed from slow motion to 16x.
- Log lines, messages and changes arrive in one callback.

**GMLibretro contains no emulator, game or BIOS.** Each core has its own licence, and some of the best known can't be used
in a commercial game: read [Cores and their licences](docs/CORES_AND_LICENCES.md) first.

## When to use it

**A good choice for:**

- An arcade machine or console inside your game world that plays a real retro game, with sound and saves.
- Reading or changing the retro game's memory, such as its score or lives, from GML.

**Better with something else:**

- Your own retro mini-game: make it in GameMaker, with no emulator licence to check and web support too.
- Games you sell: some well-known cores can't be used commercially, so check the licence of each core and game first.
- Web games, or consoles that need the graphics card to emulate: neither is supported.

## Status (2026-12-31)

| Platform | Built | Verified |
|---|---|---|
| Windows x64 | yes (MSVC 2022, no warnings) | demo autotest **PASS**, 126 checks (2026-12-31), runtime 2024.14.4.268; screenshots looked at. The Arcade page's steady sound was skipped: the PC draws it too slowly to judge |
| macOS (x86_64 + arm64) | yes (no warnings) | demo autotest **PASS**, 127 checks (2026-12-31), Mac mini (arm64); screenshots looked at |
| Android (arm64-v8a, armeabi-v7a, x86_64) | yes (NDK r27c, no warnings, 16 KB pages) | demo autotest **PASS**, 118 checks: Pixel 9 (Android 17, real phone, silent) and the Android 15 arm64 emulator (60 fps, screenshots looked at). armeabi-v7a and x86_64 not run |
| iOS (device arm64, simulator arm64 + x86_64) | yes (xcframework; the demo cores as embedded frameworks, minimum iOS 15) | demo autotest **PASS**, 114 checks, iPhone 13 (iOS 27.2) |
| Linux x64 | yes (clang 14 on Ubuntu 22.04, no warnings) | demo autotest **PASS**, 126 checks (2026-12-31), Ubuntu 24.04 in a virtual machine; screenshots looked at. Sound timing not judged: the machine has no GPU and draws 1-16 fps |
| HTML5 | not supported ([why](docs/PLATFORMS.md#html5)) | |

Android and iOS were tested on 2026-12-22, before the demo got its 3D arcade, the Rooms page and the TIC-80 games; the library is
the same since. Not run there with the new pages. What they show there (the arcade without the TIC-80 core) was run on Linux: 125 checks.

Never tried: how it sounds to a person (the checks count and compare samples, and the phone runs play at volume 0), playing
with a real gamepad, cores other than the test core, SameBoy and TIC-80, and Android's 32-bit ARM and x86_64 libraries.

## Quick start

```gml
// Create
core = libretro_core_load(libretro_core_file_name("sameboy"));      // cores/sameboy_libretro.dll, .dylib...
if (core < 0) show_debug_message(libretro_last_error());
else if (libretro_content_load_any(core, "games/tobu.gb") < 0) show_debug_message(libretro_last_error());
else libretro_save_ram_load(core, "tobu.sav");
screen = -1;

// Step
if (core > 0)
{
    libretro_input_send(core, 0, libretro_joypad_from_keyboard() | libretro_joypad_from_gamepad(0), 0);
    libretro_update(core, delta_time / 1000000);
}

// Draw
if (core > 0)
{
    screen = libretro_video_update_surface(core, screen);
    libretro_video_draw(core, screen, 0, 0, room_width, room_height);
}

// Clean Up
if (core > 0)
{
    libretro_save_ram_save(core, "tobu.sav");
    libretro_core_unload(core);
}
if (surface_exists(screen)) surface_free(screen);
```

On a machine in a 3D world, put the surface on a model:
`vertex_submit(screen_model, pr_trianglelist, surface_get_texture(screen))`.

## Install

1. Copy the extensions `GMLibretro` and `ExtensionCore`, and the scripts `GMLibretro_API`, `GMLibretro_Tools`,
   `ExtensionCore_api` and `ExtensionCore_exports` into your project.
2. Get a core for each platform (from its authors, libretro's [buildbot](https://buildbot.libretro.com), or your own
   build) and put it where [Platforms](docs/PLATFORMS.md) says. Keep its licence text with your game.
3. Native binaries aren't in this repository: build them with the scripts under [Building](#building).

## Things to know

- **Errors.** A handle or a count when it worked, a negative `LibretroError` when not; structs have an `error` field.
  `libretro_last_error()` says in English what went wrong, with the core's own reason when it refuses a game.
- **Loading a core runs its code** inside your game. Only load libraries you trust, and tell your players if they can add
  their own. A core that crashes takes the game with it; C++ exceptions are caught (`CoreException`).
- **Time.** `libretro_update(core, seconds)` runs as many frames as the machine would have, at any game speed. Pictures of
  a 60 Hz machine on a 60 Hz screen are sometimes shown twice, as their clocks differ a little.
  `libretro_run(core, n)` runs exactly n frames, for tests and fast-forwarding.
- **Cost.** A Game Boy frame took 0.8 ms on a Pixel 9, 0.9 ms on the Mac mini and in its Android emulator, and 2.1 ms on the Windows PC, on the game's thread. Pause machines that
  nobody sees: don't call `libretro_update`.
- **Sound.** *Speaker* mode (the default) answers fastest and keeps 64 ms ready; it adapts its speed by up to 0.5 % to
  stay steady, and keeps more ready for a while after a hitch. `libretro_audio_set_position` sets volume and pan for a
  machine in your world. `LibretroAudioQueue` plays through GameMaker instead, about 80 ms later.
- **The save area on Android.** Android's runner doesn't tell extensions where it is. The script `GMLibretro_Tools` passes
  `game_save_id` to `libretro_set_save_area` when the game starts. If you leave that script out, call it yourself first:
  otherwise files in the save area aren't found, and the cores' own saves go to the cache, which Android may empty.
- **Save states** only fit the same core version, game and options. For what players must keep, save the battery RAM.
- **Rewinding.** Keep a save state of each frame (`libretro_state_save_new`) and load them backwards. SameBoy's are small enough
  for minutes of play: see `history` in `obj_lr_arcade`.
- **Vertical arcade games** say so with `LibretroVideoInfo.rotation`; `libretro_video_draw` turns them.
- **Buffers** that an extension fills don't move GameMaker's used size: call `buffer_set_used_size` before `buffer_save`
  or `buffer_set_surface` (the helpers do it).
- **3D and OpenGL.** With `matrix_set`, a picture drawn into a surface is upside down on one of Direct3D and OpenGL. `LrStage` in
  `scr_lr_stage` turns the projection over where needed; `camera_apply` does it by itself.

The full reference is in [spec.gmidl](source/GMLibretro_gml/extensions/GMLibretro/source/spec.gmidl), where every
function has its comment, and in [docs/extgen_docs.js](docs/extgen_docs.js). The helpers are in
[GMLibretro_Tools](source/GMLibretro_gml/scripts/GMLibretro_Tools/GMLibretro_Tools.gml).

### Not supported (yet)

Hardware-rendered cores (OpenGL, Vulkan), netplay, subsystems (Super Game Boy's two cartridges), RetroAchievements,
microphone, camera, sensors and MIDI. Cores are told so, and most do without.

## Demo

[source/GMLibretro_gml/GMLibretro.yyp](source/GMLibretro_gml/GMLibretro.yyp)

![The Arcade page: walk to a machine and play it](docs/images/arcade_room.png)

- **Arcade:** an arcade at night with eight machines that all run at once: five different games on two cores (SameBoy and
  TIC-80), each machine with its own memory. Each screen lights the room with the colours of its game. The TIC-80 core is in the
  demo for Windows, macOS and Linux; elsewhere the eight machines play two Game Boy games.
  - Walk with WASD, the arrows, a gamepad or a finger. Click or tap a machine, or press E next to it, to sit down and play;
    Esc or *Leave* gets up. Until then a bot plays each machine ([tools/arcade_bots](tools/arcade_bots/README.md)).
  - **L** or *Light picture* draws a smaller picture without haze and mirrors, for slow graphics cards. Measured at 1280 x 720:
    on an Intel HD 630 about 57 fps instead of 20 to 24; a Mac mini draws the full picture at 50 to 57.
  - While you play: **1** saves a state and **2** goes back to it; hold **R** to rewind, **C** for slow motion, **V** for fast
    forward. The same buttons are on the screen, for a finger.
  - **The old game opens a door.** The number over the door is how high the player has climbed in Tobu Tobu Girl, read from the
    console's memory with `libretro_memory_peek`. At the top the door opens. Behind it another game's own picture is the floor,
    and two balls roll where that game's players are. See `lr_arcade_door`.
  - **A game's memory as blocks:** the table shows Paint Duel's board, read with `libretro_memory_read` in every step (`LrBlocks`).
  - **A game as a prize:** collect the three coins, and the present in the row opens: a machine is inside (`LrPrize`).
  - **K** shows rings on the floor, as wide and bright as each machine sounds where you stand (`libretro_audio_set_position`).
  - Saving, loading and rewinding are for the Game Boy games: TIC-80's core has no save states of the running game.
  - The start-up screen of the console is skipped: the machines run their first seconds before they are shown.
  - On iPhone and iPad a core can be loaded once, so there two copies run and the other machines show their pictures.
- **Rooms:** five more uses, each played by a bot until you press a button. Keys 1 to 5 change the room (`scr_lr_rooms`).
  - *Handheld:* the game on a small console in somebody's hands.
  - *TV and console:* a cartridge goes in, the core starts, its picture is on the TV.
  - *Two players:* two people on a sofa, each with a gamepad (`libretro_input_set_joypad` with port 0 and 1).
  - *Wall of screens:* twelve cores at once.
  - *Picture as light:* nine lamps take their colours from the nine parts of the picture (`libretro_video_read`).

  ![Four of the rooms](docs/images/rooms.jpg)

- **Player:** one machine and everything at hand: speed, reset, states, sound mode, options. *Open...* takes any core and
  game from your computer.
- **Self-test:** the checks of `scr_lr_demo_checks`; the autotest adds those of the Arcade page.

The Arcade page is new since the Android and iOS runs in the table above: it was only run on Windows, macOS and Linux.

Both games are free homebrew, with credits in the menu and in `licences.txt`.

### Autotest

`GMLIBRETRO_AUTOTEST=1` or the argument `-autotest` runs the self-test, visits the pages, saves screenshots and
`gmlibretro_autotest_log.txt` to the save folder, and quits. The last line is `RESULT=PASS` or `RESULT=FAIL`.

The self-test runs a [test core](cores/testcore/testcore.cpp) whose pixels, sound and memory follow formulas. It compares
every pixel in the three formats (and their CRC-32, worked out apart from GMLibretro), every sound sample, what the core saw
of each input, save states that lead to the same future, two copies with separate memories, refused games, exceptions and
events. SameBoy's picture after 300 frames has the same CRC-32 on Windows and macOS.

## Building

Every script has its usage at the top.

| What | Where | Script |
|---|---|---|
| Windows DLL and cores | a Windows PC with VS 2022 (SameBoy: clang-cl, the one in an Android NDK works) | `tools/windows/build.ps1` |
| macOS library; cores | a Mac with Xcode, CMake, Ninja | `tools/mac/run_autotest.sh` (builds, then tests); `tools/mac/build_cores.sh` |
| iOS xcframework | the same | `tools/mac/build_ios.sh` |
| Android libraries and cores | any PC with NDK r27+ | `tools/windows/build_android.ps1 -Ndk <folder>` |
| Android APK of the demo | a PC with the Android SDK | `tools/windows/lr_android.ps1 [-Autotest]` |
| Autotest on the Android emulator | a Mac with one | `tools/mac/run_android.sh <apk>` |
| Linux library and cores | Linux with clang, CMake, Ninja (the oldest you support: built on Ubuntu 22.04, they need glibc 2.34) | `tools/linux/build.sh` |
| Autotest on Windows | | `tools/windows/run_autotest_task.ps1` |
| SameBoy's sources | | `cores/sameboy/get_sources.sh` |

After a change to `spec.gmidl`, run extgen, then `tools/mac/pull_generated.sh` (it also puts back the *final*
function that extgen empties). `tools/gen_demo_yy.py` writes the demo's resource files.

## Support

GMLibretro is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licence

GMLibretro: free to use, also in games you sell. Your game's credits must say "Uses GMLibretro by Kaguva". See [LICENSE](LICENSE).
What it uses, and what the demo contains: [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
