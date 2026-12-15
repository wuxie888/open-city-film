#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
if [ ! -x finale ] || [ finale.mm -nt finale ]; then
  clang++ -fobjc-arc -std=c++17 -O3 -framework Metal -framework Foundation -framework CoreGraphics -framework ImageIO finale.mm -o finale
fi
start=${1:-0}
stride=${2:-1}
width=${3:-1920}
frames=${4:-87}
out=${5:-out}
mkdir -p "$out"
./finale finale.metal pudong.png "$start" "$stride" "$width" "$frames" | ffmpeg -v error -y -f rawvideo -pixel_format rgba -video_size "${width}x$((width*9/16))" -framerate 25 -i - -pix_fmt rgb24 -compression_level 2 -threads 4 -start_number "$start" "$out/%03d.png"
