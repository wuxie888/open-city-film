#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
plate=${1:-src.png}
dest=${2:-out}
mkdir -p "$dest"
clang++ -std=c++17 -fobjc-arc -O3 -framework Foundation -framework CoreGraphics -framework ImageIO -framework Metal silk.mm -o silk
./silk "$plate" | ffmpeg -v error -y -f rawvideo -pixel_format rgba -video_size 1920x1080 -framerate 25 -i pipe:0 -pix_fmt rgb24 -compression_level 2 -start_number 0 "$dest/%03d.png"
test -s "$dest/047.png"
if [[ "${PREVIEW:-0}" == "1" ]]; then
  ffmpeg -v error -y -framerate 25 -i "$dest/%03d.png" -vf 'select=eq(n\,0)+eq(n\,8)+eq(n\,16)+eq(n\,25)+eq(n\,36)+eq(n\,47),scale=800:-2,tile=2x3' -frames:v 1 -pix_fmt yuvj444p -q:v 2 review.jpg
  ffmpeg -v error -y -framerate 25 -i "$dest/%03d.png" -frames:v 48 -c:v libx264 -pix_fmt yuv420p -crf 14 -preset fast -movflags +faststart ribbon.mp4
fi
