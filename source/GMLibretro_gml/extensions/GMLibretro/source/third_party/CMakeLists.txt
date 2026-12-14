cmake_minimum_required(VERSION 3.18)

# =============================================================================
# third_party, vendored (headers only: no library to link):
#  - libretro/libretro.h: the libretro API (MIT), from https://github.com/libretro/libretro-common commit ae22deb
#  - miniaudio/miniaudio.h: the sound device (public domain or MIT-0), 0.11.21; implementation in src/native/lr_miniaudio.cpp
# =============================================================================
add_library(ext_third_party INTERFACE)

foreach(_h libretro/libretro.h miniaudio/miniaudio.h)
  if(NOT EXISTS "${CMAKE_CURRENT_LIST_DIR}/${_h}")
    message(FATAL_ERROR "[third_party] ${_h} not found. Searched: ${CMAKE_CURRENT_LIST_DIR}/${_h}")
  endif()
endforeach()

# SYSTEM: our strict build must not see warnings from these headers
target_include_directories(ext_third_party SYSTEM INTERFACE
  "${CMAKE_CURRENT_LIST_DIR}/libretro" "${CMAKE_CURRENT_LIST_DIR}/miniaudio")

if(ANDROID)
  target_link_libraries(ext_third_party INTERFACE dl log)
elseif(APPLE)
  target_link_libraries(ext_third_party INTERFACE "-framework CoreFoundation" "-framework CoreAudio" "-framework AudioToolbox")
elseif(UNIX)
  target_link_libraries(ext_third_party INTERFACE dl m pthread)
endif()
