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
shot 0 47 01
shot 47 33 05
shot 80 22 06
shot 102 32 07
shot 134 27 08
shot 161 22 12
shot 183 16 13
shot 199 22 14
shot 221 22 15
shot 243 16 16
shot 259 17 20
shot 276 21 22
shot 297 22 23
shot 319 32 25
shot 351 28 26
shot 379 22 28
shot 401 99 30
