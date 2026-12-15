#!/bin/bash
# Render frames 000 to 059. Optionally pass the full artboard and a destination.
set -euo pipefail
cd "$(dirname "$0")"
plate=${1:-src.png}
dest=${2:-out}
mkdir -p "$dest"
clang++ -std=c++17 -fobjc-arc -O3 -framework Foundation -framework CoreGraphics -framework ImageIO -framework Metal clock.mm -o clock
./clock "$plate" | ffmpeg -v error -y -f rawvideo -pixel_format rgba -video_size 1920x1080 -framerate 25 -i pipe:0 -pix_fmt rgb24 -compression_level 2 -start_number 0 "$dest/%03d.png"
test -s "$dest/059.png"
if [[ "${PREVIEW:-0}" == "1" ]]; then
  ffmpeg -v error -y -framerate 25 -i "$dest/%03d.png" -vf 'select=eq(n\,0)+eq(n\,28)+eq(n\,59),scale=960:-2,tile=1x3' -frames:v 1 -q:v 2 review.jpg
  ffmpeg -v error -y -framerate 25 -i "$dest/%03d.png" -frames:v 60 -c:v libx264 -pix_fmt yuv420p -crf 14 -preset fast -movflags +faststart clock.mp4
fi
