# The arcade's bots

The machines of the demo's arcade play by themselves until someone sits down. Their buttons were found by a search that
uses what GMLibretro also gives a game: saved states and the console's memory.

1. `climb_tobu.py 1 360 14` (and 2, 3) finds a climb in Tobu Tobu Girl.
2. `solve_libbet.py` plays the first floors of Libbet and the Magic Floor.
3. `make_bots.py` writes both into `datafiles/games/bots.json`.

The arcade's newer games have their own search, `seek_new.py`. TIC-80 has no whole save states, so there the program copies
itself (`fork`, macOS and Linux only): each copy tries a plan, and the best one is played.

- `seek_new.py panda 1 1` (level, seed), `nib 1`, `paint 1`, `train 2` (seed), `tobu 1 1` (level, seed; Tobu Tobu Girl Deluxe).
- Each writes a `bot_*.json` with the opening (`boot`) and the presses (`keys`): `[frames, buttons, second player's buttons,
  pointer x, pointer y]`. They were put into `bots.json` by hand.
- The bots start later levels by writing the level's number into the game's save area (`[-2, place, number]`).

They need Python 3 and a SameBoy core for your computer (`LR_CORE=<file>`), nothing else. The bots press the same buttons
at the same pictures, so they fit this version of the core and of the games.
