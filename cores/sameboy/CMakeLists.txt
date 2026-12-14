# SameBoy (Game Boy / Game Boy Color, MIT) as a libretro core, for the demo. Its own makefile needs hexdump and a Unix
# shell; this does the same with CMake on Windows, macOS, Linux and Android.
#     bash get_sources.sh, then cmake -S . -B <build> -DCORE_OUT=<folder for the library>
# SameBoy is written in GNU C: it needs clang or gcc (on Windows clang-cl, for example the one of the Android NDK).
cmake_minimum_required(VERSION 3.18)
project(sameboy_libretro LANGUAGES C)
set(SAMEBOY_DIR "${CMAKE_CURRENT_LIST_DIR}/SameBoy" CACHE PATH "SameBoy's sources (get_sources.sh)")
set(CORE_OUT "${CMAKE_BINARY_DIR}" CACHE PATH "Where the library goes")
if(NOT EXISTS "${SAMEBOY_DIR}/libretro/libretro.c")
  message(FATAL_ERROR "SameBoy's sources not found in ${SAMEBOY_DIR}: run get_sources.sh")
endif()
if(MSVC AND NOT CMAKE_C_COMPILER_ID STREQUAL "Clang")
  message(FATAL_ERROR "SameBoy needs clang: -DCMAKE_C_COMPILER=clang-cl")
endif()

# SameBoy's own start-up programs (open source, not Nintendo's) as C arrays
set(BOOT "")
foreach(b agb cgb dmg sgb sgb2)
  file(READ "${SAMEBOY_DIR}/BootROMs/prebuilt/${b}_boot.bin" hex HEX)
  string(REGEX REPLACE "(..)" "0x\\1, " bytes "${hex}")
  file(WRITE "${CMAKE_BINARY_DIR}/boot/${b}_boot.c"
    "const unsigned char ${b}_boot[] = { ${bytes} };\nconst unsigned ${b}_boot_length = sizeof(${b}_boot);\n")
  list(APPEND BOOT "${CMAKE_BINARY_DIR}/boot/${b}_boot.c")
endforeach()

set(LR "${SAMEBOY_DIR}/libretro/libretro-common")
set(CORE gb sgb apu memory mbc timing display symbol_hash camera sm83_cpu joypad save_state random rumble)
list(TRANSFORM CORE PREPEND "${SAMEBOY_DIR}/Core/")
list(TRANSFORM CORE APPEND ".c")
set(COMMON compat/compat_posix_string compat/compat_snprintf compat/compat_strcasestr compat/compat_strl
  compat/fopen_utf8 encodings/encoding_utf file/file_path file/file_path_io streams/file_stream
  streams/file_stream_transforms string/stdstring time/rtime vfs/vfs_implementation)
list(TRANSFORM COMMON PREPEND "${LR}/")
list(TRANSFORM COMMON APPEND ".c")

add_library(sameboy_libretro SHARED ${CORE} ${BOOT} ${COMMON} "${SAMEBOY_DIR}/libretro/libretro.c")
file(STRINGS "${SAMEBOY_DIR}/version.mk" version REGEX "VERSION")
string(REGEX REPLACE "VERSION := *" "" version "${version}")
target_include_directories(sameboy_libretro PRIVATE "${SAMEBOY_DIR}" "${LR}/include")
target_compile_definitions(sameboy_libretro PRIVATE __LIBRETRO__ GB_INTERNAL _GNU_SOURCE _USE_MATH_DEFINES NDEBUG
  GB_DISABLE_TIMEKEEPING GB_DISABLE_REWIND GB_DISABLE_DEBUGGER GB_DISABLE_CHEATS "GB_VERSION=\"${version}\"")
set_target_properties(sameboy_libretro PROPERTIES C_STANDARD 11 C_EXTENSIONS ON C_VISIBILITY_PRESET hidden)
if(MSVC)
  target_compile_options(sameboy_libretro PRIVATE -w "/FI${CMAKE_CURRENT_LIST_DIR}/windows/shim.h")
  # what Windows' C library lacks (unistd.h, ssize_t, vasprintf)
  target_include_directories(sameboy_libretro BEFORE PRIVATE "${CMAKE_CURRENT_LIST_DIR}/windows")
  target_compile_definitions(sameboy_libretro PRIVATE _CRT_SECURE_NO_WARNINGS)
else()
  target_compile_options(sameboy_libretro PRIVATE -w)
  target_link_libraries(sameboy_libretro PRIVATE m)
endif()
include("${CMAKE_CURRENT_LIST_DIR}/../core_library.cmake")
core_library(sameboy_libretro)
