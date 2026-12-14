# GMLibretro's test core (see testcore.cpp). Usage: cmake -S . -B <build> -DCORE_OUT=<folder for the library>
cmake_minimum_required(VERSION 3.18)
project(testcore_libretro LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_VISIBILITY_PRESET hidden)
set(CORE_OUT "${CMAKE_BINARY_DIR}" CACHE PATH "Where the library goes")

add_library(testcore_libretro SHARED testcore.cpp)
target_include_directories(testcore_libretro PRIVATE
  "${CMAKE_CURRENT_LIST_DIR}/../../source/GMLibretro_gml/extensions/GMLibretro/source/third_party/libretro")
include("${CMAKE_CURRENT_LIST_DIR}/../core_library.cmake")
core_library(testcore_libretro)
if(MSVC)
  target_compile_options(testcore_libretro PRIVATE /W4 /EHs /wd4297) # one of its functions throws on purpose
  target_compile_definitions(testcore_libretro PRIVATE _CRT_SECURE_NO_WARNINGS)
else()
  target_compile_options(testcore_libretro PRIVATE -Wall -Wextra)
endif()
