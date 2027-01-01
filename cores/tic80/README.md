# The TIC-80 core and its games

[TIC-80](https://github.com/nesbox/TIC-80) is a small made-up console with a wide picture (240 x 136). The demo has its core
for **Windows x64, macOS and Linux x64** so far; on the other platforms the arcade shows its Game Boy games.

```bash
bash cores/tic80/get_sources.sh     # TIC-80 at the tested commit, with changes.patch
bash cores/tic80/build.sh           # on a Mac; LLVM_MINGW=<folder> also builds the Windows library. On Linux: the Linux library
```

`changes.patch` changes three things, all so that a bot's button presses always lead to the same game:

- Lua's `math.random` has its own numbers. Else it takes the C library's, which every core and the game around them share.
- They start again when the game starts again, and Lua's hash seed is fixed.

**Save states:** the core's states only hold a game's save area (`pmem`), not the running game. Rewinding and loading a state
don't work with it.

## Games

| File | Game | Licence |
|---|---|---|
| `panda.tic` | [8 Bit Panda](https://github.com/btco/panda) by Bruno Oliveira. Changed: the author's code was put into the cartridge | Apache 2.0 |
| `nibiruman.tic` | [Nibiruman:2080](https://github.com/tasogare66/nibiruman) by tasogare66, unchanged | MIT; its Vec2: New BSD |
| `paint_duel.tic`, `night_train.tic` | made for this demo, sources in `games/` | MIT, Kaguva |

`games/make_games.py` makes the cartridges.

## Licence of the core

MIT, with parts under other licences. One of them is **blip_buf (LGPL 2.1 or later)**: if you ship this core, ship its licence
text and say where the sources are, as `datafiles/cores/tic80_licences.txt` does.
