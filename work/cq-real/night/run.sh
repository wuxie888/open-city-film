#!/bin/bash
set -eo pipefail
cd "$(dirname "$0")"
test -x night && test night -nt night.mm || clang++ -fobjc-arc -std=c++17 -O3 -framework Metal -framework Foundation -framework CoreGraphics -framework ImageIO night.mm -o night
mkdir -p "${5:-out}"
./night night.metal ../../../cities/chongqing/stills/26.png "${1:-0}" "${2:-1}" "${3:-1920}" "${4:-118}" | ffmpeg -v error -y -f rawvideo -pixel_format rgba -video_size "${3:-1920}x$((${3:-1920}*9/16))" -framerate 25 -i - -pix_fmt rgb24 -compression_level 2 -threads 4 -start_number "${1:-0}" "${5:-out}/%03d.png"
