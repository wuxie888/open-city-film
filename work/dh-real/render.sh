#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
w=${W:-1920}; out=${OUT:-frames}; stride=${STRIDE:-1}
mkdir -p "$out"
cat head.m dawn.m road.m pigment.m art.m lake.m foot.m > light.metal
selection="${*:-all}"
shot(){
  if [[ "$selection" != all && " $selection " != *" $1 "* ]]; then return 0; fi
  first=$1; length=$2; img=plates/$3.png; alt=${4:-$img}
  echo "$first ... $((first+length-1))    $img"
  ./run "$img" "$alt" "$w" "$first" "$length" "$stride" | ffmpeg -nostdin -loglevel error -y -f rawvideo -pixel_format rgba -video_size "${w}x$((w*9/16))" -framerate 25 -i pipe:0 -pix_fmt rgb24 -threads 5 -compression_level 2 -start_number "$first" "$out/%03d.png"
}
shot 0 35 02
shot 35 25 01
shot 127 21 08
shot 148 27 11
shot 175 27 13
shot 202 27 14
shot 229 14 16 plates/17.png
shot 243 9 17
shot 252 8 18
shot 260 9 19
shot 269 10 20 
shot 279 12 21
shot 291 13 22
shot 304 29 23 plates/24.png
shot 333 15 25
shot 396 18 27 plates/28.png
shot 414 24 27 plates/28.png
shot 438 62 spring
