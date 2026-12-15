#!/bin/bash
# Rebuild the 67-frame, 25 Hz caravan shot locally.
set -euo pipefail
cd "$(dirname "$0")"
src=${1:-src.png}
dest=${2:-out}
mkdir -p "$dest"
c++ -O3 -ffast-math -std=c++17 -pthread caravan.cpp -o caravan
ffmpeg -v error -i "$src" -frames:v 1 -f rawvideo -pix_fmt rgb24 pipe:1 | ./caravan | ffmpeg -v error -y -f rawvideo -pixel_format rgb24 -video_size 1920x1080 -framerate 25 -i pipe:0 -compression_level 2 -pix_fmt rgb24 -start_number 0 "$dest/%03d.png"
test -s "$dest/066.png"
