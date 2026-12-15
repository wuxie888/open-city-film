#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
w=${W:-1920}; out=${OUT:-frames}; stride=${STRIDE:-1}
mkdir -p "$out"
cat lens.metal objects.metal open.metal scenes.metal end.metal > light.metal
bash boot.sh
selection="${*:-all}"
shot(){
  if [[ "$selection" != all && " $selection " != *" $1 "* ]]; then return 0; fi
  first=$1; length=$2; img=plates/$3.png; alt=${4:-$img}
  echo "$first ... $((first+length-1))    $img"
  ./run "$img" "$alt" "$w" "$first" "$length" "$stride" | ffmpeg -nostdin -loglevel error -y -f rawvideo -pixel_format rgba -video_size "${w}x$((w*9/16))" -framerate 25 -i pipe:0 -pix_fmt rgb24 -threads 4 -compression_level 1 -start_number "$first" "$out/%03d.png"
}
shot 0 51 01
shot 51 30 03
shot 81 29 07
shot 110 24 10
shot 134 24 11
shot 158 23 13
shot 181 24 14
shot 205 18 15
shot 223 29 16
shot 252 18 17
shot 270 17 18
shot 287 24 19
shot 311 23 20
shot 334 24 22
shot 358 23 26
shot 381 18 27
shot 399 12 28
shot 411 18 29
shot 429 71 30
