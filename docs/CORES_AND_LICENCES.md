# Cores and their licences

GMLibretro (MIT) contains no emulator, no game and no BIOS. Whatever you ship in your game comes with its own licence:
**the core**, **the games it runs** and **any BIOS file** are three separate things, and you need the right to ship each
one. This page is a guide by developers, not legal advice.

## What each kind of licence means for a game you sell

| Licence | Can a commercial game ship the core? | What you have to do |
|---|---|---|
| **MIT, BSD, zlib, CC0 / public domain** | Yes | Include the licence text in your credits or a licences file |
| **MPL 2.0** | Yes | The same, and offer the source of the core's files, including your changes to them. Your game stays yours |
| **LGPL 2.1** | Yes, as a separate library (which a core is) | Include the licence, offer the core's source, let players replace the library. iOS makes the last part hard |
| **GPL 2 / 3** | Only with care: ask a lawyer | The core's source has to be offered. Whether the *game* that loads it must be GPL too is disputed: the FSF says that a program and its plug-ins that share data structures are one work. The safe reading is that a closed game must not ship a GPL core. In the App Store and on consoles it isn't possible at all |
| **Non-commercial, old MAME licence** | **No** | Not in a game that is sold, and not in a free one with ads or purchases. Write to the authors for a licence |

A player who adds a core of their own choice is another matter: then you don't distribute it. The demo's *Player* page
(Open...) works that way on Windows, macOS and Linux. It isn't possible on iOS, nor in an Android app from Google Play.

## Common cores

The licence column is what libretro publishes for each core in
[libretro-core-info](https://github.com/libretro/libretro-core-info) and on its
[licences page](https://docs.libretro.com/development/licenses/), read on 2026-12-11. Check the core's own repository before you
ship: licences change, and parts of a core can have another one.

**Can ship** column: yes = permissive; source = yes, offering the core's source; care = GPL, see above; no = non-commercial.
**GPU** = it needs hardware rendering, which GMLibretro doesn't give yet (some can also draw in software).

### Free to use in a commercial game

| Core | Runs | Licence | Can ship | BIOS |
|---|---|---|---|---|
| **SameBoy** (the demo's) | Game Boy, Game Boy Color | MIT | yes | not needed: it has open ones |
| mGBA | Game Boy Advance, Game Boy | MPL 2.0 | source | not needed |
| QuickNES | NES | LGPL 2.1+ | source | not needed |
| Handy | Atari Lynx | zlib | yes | needed, copyrighted |
| Geolith | Neo Geo AES / MVS | BSD 3 / MIT | yes | needed, copyrighted |
| GW | Game & Watch simulators | zlib | yes | none |
| CrocoDS | Amstrad CPC | MIT | yes | |
| Ardens | Arduboy | MIT | yes | none |
| TIC-80 | TIC-80 fantasy console | MIT | yes | none |
| WASM-4 | WASM-4 fantasy console | ISC | yes | none |
| LowRes NX | LowRes NX fantasy console | zlib | yes | none |
| FAKE-08 | PICO-8 cartridges | MIT | yes | none |
| Uzem | Uzebox | MIT | yes | none |
| Potator | Watara Supervision | public domain | yes | none |
| Vircon32 | Vircon32 fantasy console | BSD 3 | yes | its own; **GPU** |
| Lutro | games written in Lua | MIT | yes | none |
| Mr.Boom | a Bomberman-like game | MIT | yes | none |
| GameTank | GameTank (a new 8-bit console) | MIT | yes | none |
| ChaiLove | games written in ChaiScript | MIT | yes | none |
| Craft | a block world | MIT | yes | none |
| doukutsu-rs | Cave Story's engine | MIT | yes (the engine) | game data not included; **GPU** |
| 2048 | the puzzle | public domain | yes | none |
| Anarch | a small shooter, complete | CC0 | yes | none |

The fantasy consoles and Uzebox suit an arcade cabinet well: their cores are permissive and they have hundreds of small
games, whose authors can be asked (each game has its own licence).

### GPL: source, and care

| Core | Runs | Licence | BIOS | GPU |
|---|---|---|---|---|
| Gambatte, TGB Dual | Game Boy, Color | GPL 2 | not needed | |
| Gearboy / Gearsystem / Geargrafx | Game Boy / Master System, Game Gear / PC Engine | GPL 3 | not needed (CD games: needed) | |
| VBA-M, gpSP | Game Boy Advance | GPL 2 | optional / needed | |
| FCEUmm, Nestopia | NES | GPL 2 | not needed (disk system: needed) | |
| Mesen, Mesen-S | NES, SNES | GPL 3 | not needed | |
| bsnes, higan | SNES | GPL 3 | some chips need one | |
| BlastEm, SMS Plus GX | Mega Drive, Master System | GPL 3, GPL 2 | not needed | |
| Beetle PSX, PCSX ReARMed, SwanStation | PlayStation | GPL 2, 2, 3 | needed (PCSX ReARMed has a substitute) | not needed: software works |
| Beetle PCE, NeoPop, WonderSwan | PC Engine, Neo Geo Pocket, WonderSwan | GPL 2 | CD games: needed | |
| MAME (current), MAME 2016 | arcade | GPL 2+ as a whole | many boards | |
| Stella, ProSystem | Atari 2600, 7800 | GPL 2 | not needed | |
| FreeIntv, vecx, blueMSX, VICE, PUAE | Intellivision, Vectrex, MSX, C64, Amiga | GPL 2, 3, 2, 2, 2 | FreeIntv, PUAE: needed | vecx |
| Mupen64Plus-Next, ParaLLEl N64 | Nintendo 64 | GPL 2 | | yes |
| DeSmuME, melonDS | Nintendo DS | GPL 2, 3 | optional | software works |
| Dolphin, PPSSPP, Flycast | GameCube and Wii, PSP, Dreamcast | GPL 2+, 2, 2 | Flycast: needed | yes |

### Not in a commercial game

| Core | Runs | Licence |
|---|---|---|
| Snes9x (all versions) | SNES | non-commercial |
| Genesis Plus GX (and Wide) | Mega Drive, Master System, Mega CD | non-commercial |
| PicoDrive | Mega Drive, 32X, Mega CD | old MAME licence, non-commercial |
| FinalBurn Neo, FB Alpha | arcade, Neo Geo | non-commercial |
| MAME 2000, 2003, 2003-Plus, 2010 | arcade | old MAME licence, non-commercial |
| fMSX | MSX | non-commercial |
| Opera | 3DO | LGPL with non-commercial parts |
| Cannonball | OutRun's engine | non-commercial |

These are the ones most people know, and the best-known arcade cores are among them. For a commercial game with an
**arcade** machine in it, the realistic ways are: a small game of your own as a core or in GML, a licensed game with a
permissive core, or a home console core.

## Games

- **Commercial ROMs** (old ones too, and "abandoned" ones) are copyrighted: you need a licence from whoever owns the game
  today. Owning the cartridge does not give you the right to ship its contents.
- **Homebrew** has a licence like any program. "Free to download" is not "free to include in a game": look for an open
  licence, or ask. Good places: [Homebrew Hub](https://hh.gbdev.io) (its database has a licence field),
  [itch.io](https://itch.io/games/tag-homebrew), and the authors themselves. Many are glad to be asked, and paid.
- Watch the parts: code under MIT can come with art or music that can't be used commercially.
- A Game Boy cartridge's header contains Nintendo's logo, which the machine checks and shows when it starts. A core with
  open start-up programs, as SameBoy, shows it as well (the small "Nintendo" under SameBoy's own logo). In a commercial
  game, start from a save state made after it, or hide the first seconds.

## BIOS files

BIOS and firmware files are copyrighted by the console's maker and **can't be shipped**. Use cores that don't need one,
or that have an open substitute. The System directory (`libretro_get_directory(LibretroDirectory.System)`) is where a
player can put their own.

## What the demo contains

| Part | Author | Licence |
|---|---|---|
| SameBoy 0.15.4 (libretro's fork, commit aa158a8) and its start-up programs | Lior Halphon | Expat (MIT) |
| Tobu Tobu Girl (`tobu.gb`) | Tangram Games | code MIT, art, text, sound and music CC BY 4.0 |
| Tobu Tobu Girl Deluxe (`tobudx.gb`) | Tangram Games, music by potato-tan | code MIT, art, text, sound and music CC BY 4.0 |
| TIC-80 (commit 3f80fb39, with `cores/tic80/changes.patch`), Windows, macOS and Linux | Vadim Grigoruk | MIT; its blip_buf: LGPL 2.1 or later |
| 8 Bit Panda (`panda.tic`) | Bruno Oliveira | Apache 2.0 |
| Nibiruman:2080 (`nibiruman.tic`) | tasogare66 | MIT; its Vec2: New BSD |
| Paint Duel, Night Train (`paint_duel.tic`, `night_train.tic`) | made for the demo, Kaguva | MIT |
| Libbet and the Magic Floor 0.08 (`libbet.gb`) | Damian Yerrick, Martin Korth | zlib |
| Test core and `test.gmt` | part of GMLibretro | MIT |

CC BY 4.0 asks for credit: it is on the demo's menu and in `datafiles/licences.txt`, which goes into the build.
