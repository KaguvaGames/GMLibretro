#!/bin/bash
# Copies the repo's sources (no build outputs) from this laptop to the Ubuntu VM (~/Github/GMLibretro).
set -e
cd "$(dirname "$0")/../../.."
tar cf - --exclude=out --exclude='_work*' --exclude='*.dll' --exclude='*.dylib' --exclude='*.so' --exclude='*.zip' \
  --exclude='*.xcframework' --exclude=.git --exclude='GMLibretro/cores/*/build_*' GMLibretro \
  | ssh ubuntuvm 'mkdir -p ~/Github && cd ~/Github && tar xf -'
