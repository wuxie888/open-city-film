#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
w=${W:-1920}; out=${OUT:-frames}; stride=${STRIDE:-1}
mkdir -p "$out"
cat base.m scene.m head.m movement.m foot.m > light.metal
clang++ -std=c++17 -fobjc-arc -O3 -framework Foundation -framework CoreGraphics -framework ImageIO -framework Metal run.mm -o run
selection="${*:-all}"
shot(){
  if [[ "$selection" != all && " $selection " != *" $1 "* ]]; then return 0; fi
  first=$1; length=$2; img=plates/$3.png; alt=${4:-$img}
  echo "$first ... $((first+length-1))    $img"
  ./run "$img" "$alt" "$w" "$first" "$length" "$stride" | ffmpeg -nostdin -loglevel error -y -f rawvideo -pixel_format rgba -video_size "${w}x$((w*9/16))" -framerate 25 -i pipe:0 -pix_fmt rgb24 -threads 4 -compression_level 2 -start_number "$first" "$out/%03d.png"
  test -s "$out/$(printf '%03d' "$((first+(length-1)/stride))").png"
}
shot 0 31 01
shot 31 24 02
shot 55 23 03
shot 78 24 07
shot 102 23 10
shot 125 25 11
shot 150 27 13
shot 177 21 14
shot 198 22 15
shot 220 24 16
shot 244 19 21
shot 263 16 20
shot 279 19 22
shot 298 23 24
shot 321 24 25
shot 345 24 26
shot 369 27 27
shot 396 31 29
shot 427 73 30
