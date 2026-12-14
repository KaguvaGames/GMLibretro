#!/bin/bash
# Builds libGMLibretro.so and the demo's cores for Linux x64. Run it on Linux (clang, CMake 3.22+, Ninja), on the oldest
# distribution you want to support: a library built on a newer one does not load on an older one.
#     bash tools/linux/build.sh            (RUN="jammy" puts a command in front of every cmake, such as a chroot's)
set -e
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
E="$ROOT/source/GMLibretro_gml/extensions/GMLibretro"
LOG="$ROOT/_work/linux_build.log"
mkdir -p "$ROOT/_work"; : > "$LOG"
run() { $RUN "$@" </dev/null >> "$LOG" 2>&1 || { grep -E "error|Error" "$LOG" | head -20; tail -15 "$LOG"; exit 1; }; }
cd "$E/source"
run cmake --preset linux-clang-x64-release
run cmake --build --preset linux-clang-x64-release --clean-first -j 2
for c in testcore sameboy; do
  if [ $c = sameboy ] && [ ! -d "$ROOT/cores/sameboy/SameBoy" ]; then echo "no SameBoy sources (cores/sameboy/get_sources.sh)"; continue; fi
  run cmake -S "$ROOT/cores/$c" -B "$ROOT/cores/$c/build_linux" -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_C_COMPILER=clang \
    $([ $c = testcore ] && echo -DCMAKE_CXX_COMPILER=clang++) "-DCORE_OUT=$ROOT/source/GMLibretro_gml/datafiles/cores"
  run cmake --build "$ROOT/cores/$c/build_linux" --clean-first -j 2
done
grep -E "warning:" "$LOG" | sort -u | head -20 || true
ls -l "$E"/*.so "$ROOT"/source/GMLibretro_gml/datafiles/cores/*.so
for f in "$E"/*.so "$ROOT"/source/GMLibretro_gml/datafiles/cores/*.so; do
  echo "$(basename "$f"): needs $(objdump -p "$f" | awk '/NEEDED/{printf "%s ", $2}') newest glibc $(objdump -T "$f" | grep -oE 'GLIBC_[0-9.]+' | sort -Vu | tail -1)"
done
