# Turns the Lua files here into the demo's cartridges:  python make_games.py
#     python make_games.py panda <folder>    also 8 Bit Panda's, from its author's panda.tic and panda.lua: the cartridge only
#     opens the file beside it, so the unchanged code is put inside
import os, sys
here = os.path.dirname(os.path.abspath(__file__)); out = os.path.join(here, '../../../source/GMLibretro_gml/datafiles/games/')
def code(name): return open(name, 'rb').read().replace(b'\r\n', b'\n')
def head(kind, c): return bytes([kind, len(c) & 255, len(c) >> 8, 0])
for n in ('paint_duel', 'night_train'):
    c = code(os.path.join(here, n + '.lua'))
    open(out + n + '.tic', 'wb').write(bytes([17, 0, 0, 0]) + head(5, c) + c)       # 17: the default palette and waves; 5: code
if len(sys.argv) > 2 and sys.argv[1] == 'panda':
    d = open(os.path.join(sys.argv[2], 'panda.tic'), 'rb').read(); c = code(os.path.join(sys.argv[2], 'panda.lua')); o = b''; i = 0
    while i + 4 <= len(d):
        n = d[i + 1] | d[i + 2] << 8
        o += head(d[i], c) + c if d[i] & 31 == 5 else d[i:i + 4 + n]
        i += 4 + n
    open(out + 'panda.tic', 'wb').write(o)
