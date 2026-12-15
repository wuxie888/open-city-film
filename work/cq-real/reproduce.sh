#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p frames rail/out cable/out night/out view
bash boot.sh
bash join.sh
clang++ -std=c++17 -fobjc-arc -O3 -framework Metal -framework Foundation -framework ImageIO -framework CoreGraphics ../jiang20/play.mm -o ../jiang20/play
W=1920 STEP=1 DIR=frames bash film.sh
zsh rail/render.sh
zsh cable/build.sh
bash night/run.sh
for part in 'rail 87' 'cable 136' 'night 382'; do
  set -- $part
  for x in "$1"/out/*.png; do
    i="${x##*/}"
    ln -sf "../$x" "frames/$(printf '%03d' "$((10#${i%.png}+$2))").png"
  done
done
