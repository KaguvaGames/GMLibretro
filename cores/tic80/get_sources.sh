#!/bin/bash
# Downloads TIC-80 (MIT, github.com/nesbox/TIC-80) at the commit the demo was made with, and makes our three changes to it.
#     bash cores/tic80/get_sources.sh          -> cores/tic80/TIC-80
set -e
cd "$(dirname "$0")"
COMMIT=3f80fb39
[ -d TIC-80 ] || git clone https://github.com/nesbox/TIC-80 TIC-80
git -C TIC-80 checkout -q $COMMIT
git -C TIC-80 submodule update --init --recursive
(cd TIC-80 && patch -p1 -N < ../changes.patch)
echo "TIC-80 at $COMMIT, with changes.patch"
