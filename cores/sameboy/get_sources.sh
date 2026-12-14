#!/bin/bash
# Downloads SameBoy's libretro version (MIT, github.com/libretro/SameBoy) at the commit the demo was made with.
#     bash cores/sameboy/get_sources.sh          -> cores/sameboy/SameBoy
set -e
cd "$(dirname "$0")"
COMMIT=aa158a889a48b538a0302873704a34577c8eb67d
[ -d SameBoy ] || git clone https://github.com/libretro/SameBoy SameBoy
git -C SameBoy checkout -q $COMMIT
echo "SameBoy $(cat SameBoy/version.mk) at $COMMIT"
