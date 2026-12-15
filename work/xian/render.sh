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
shot 31 21 04
shot 52 26 06
shot 78 27 07
shot 105 22 09
shot 127 21 10
shot 148 22 11
shot 170 26 12
shot 196 21 16
shot 217 15 17
shot 232 31 18
shot 263 18 24
shot 281 14 23
shot 295 15 22
shot 310 14 25
shot 324 27 26
shot 351 30 28
shot 381 119 30
