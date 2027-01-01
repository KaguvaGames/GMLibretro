#!/bin/bash
# Builds the TIC-80 core with Lua as its only language. On Linux: for Linux x64 (clang, Ninja; RUN="jammy" puts a command in
# front of cmake, such as a chroot's: build on the oldest system you support). On a Mac: for macOS (both chips), and for Windows when
# llvm-mingw is there (LLVM_MINGW=<its folder>). Needs CMake. First: get_sources.sh
set -e
cd "$(dirname "$0")"; S=$PWD/TIC-80; O=$PWD/../../source/GMLibretro_gml/datafiles/cores
OPT="-DCMAKE_BUILD_TYPE=MinSizeRel -DBUILD_LIBRETRO=ON -DBUILD_SDL=OFF -DBUILD_SOKOL=OFF -DBUILD_WITH_ALL=OFF -DBUILD_WITH_LUA=ON -DBUILD_EDITORS=OFF -DBUILD_SURF=OFF -DBUILD_PLAYER=OFF -DBUILD_TOOLS=OFF -DPREFER_SYSTEM_LIBRARIES=OFF"
if [ "$(uname)" = Linux ]; then
    $RUN cmake -S "$S" -B build_linux -G Ninja $OPT -DCMAKE_C_COMPILER=clang -DCMAKE_CXX_COMPILER=clang++
    $RUN cmake --build build_linux --target tic80_libretro -j3
    F=$(find build_linux -name 'tic80_libretro.so' | head -1); strip --strip-unneeded "$F"; cp "$F" "$O/"; exit
fi
cmake -S "$S" -B build_mac $OPT -DCMAKE_OSX_ARCHITECTURES="arm64;x86_64" -DCMAKE_OSX_DEPLOYMENT_TARGET=11.0
cmake --build build_mac --target tic80_libretro -j4
cp "$(find build_mac -name 'tic80_libretro.dylib' | head -1)" "$O/"
if [ -n "$LLVM_MINGW" ]; then
    T=$LLVM_MINGW/bin/x86_64-w64-mingw32
    cmake -S "$S" -B build_win $OPT -DCMAKE_SYSTEM_NAME=Windows -DCMAKE_C_COMPILER=$T-clang -DCMAKE_CXX_COMPILER=$T-clang++ -DCMAKE_RC_COMPILER=$T-windres -DCMAKE_SHARED_LINKER_FLAGS="-static"
    cmake --build build_win --target tic80_libretro -j4
    cp "$(find build_win -name '*tic80_libretro.dll' | head -1)" "$O/tic80_libretro.dll"
fi
