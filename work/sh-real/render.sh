#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
w=${W:-1920}; out=${OUT:-frames}; stride=${STRIDE:-1}
mkdir -p "$out"
cat head.m river.m wheel.m cafe.m suite.m pearl.m foot.m > light.metal
selection="${*:-all}"
shot(){
  if [[ "$selection" != all && " $selection " != *" $1 "* ]]; then return 0; fi
  first=$1; length=$2; img=plates/$3.png; alt=${4:-$img}
  echo "$first ... $((first+length-1))    $img"
  ./run "$img" "$alt" "$w" "$first" "$length" "$stride" | ffmpeg -nostdin -loglevel error -y -f rawvideo -pixel_format rgba -video_size "${w}x$((w*9/16))" -framerate 25 -i pipe:0 -pix_fmt rgb24 -threads 5 -compression_level 2 -start_number "$first" "$out/%03d.png"
}
shot 60 31 06 'birds/out/%03d.png'
shot 91 48 07
shot 139 32 11
shot 171 16 09
shot 187 31 10 plates/09.png
shot 218 38 18
shot 256 28 29
shot 284 16 23
shot 300 16 24
shot 316 17 19
shot 333 16 20
shot 349 13 21
shot 362 23 26
shot 385 28 30
