#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
dest=${1:-out}
if [[ $# == 2 || $# -gt 3 ]]; then echo "Usage: bash run.sh [directory [first last]]" >&2; exit 2; fi
mkdir -p "$dest"
bin="$(mktemp ./drums.XXXXXX)"
trap 'rm -f "$bin"' EXIT
clang++ -std=c++17 -O3 -fobjc-arc -framework CoreGraphics -framework ImageIO -framework Foundation -framework Metal drums.mm -o "$bin"
render() {
 if ! [[ $1 =~ ^[0-9]+$ && $2 =~ ^[0-9]+$ ]]; then echo "Numeric frame numbers required" >&2; exit 2; fi
 local a=$((10#$1)) b=$((10#$2))
 if ! ((a<=b && ((a>=0 && b<=42) || (a>=308 && b<=324)))); then echo "Select frames within 0–42 or 308–324" >&2; exit 2; fi
 "$bin" "$a" "$b" | ffmpeg -nostdin -v error -y -f rawvideo -pixel_format rgba -video_size 1920x1080 -framerate 25 -i pipe:0 -pix_fmt rgb24 -compression_level 2 -start_number "$a" "$dest/%03d.png"
 test -s "$dest/$(printf '%03d' "$b").png"
}
if [[ $# == 3 ]]; then render "$2" "$3"
else render 0 42
     render 308 324
fi
