#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
w=${W:-1920}; out=${OUT:-frames}; stride=${STRIDE:-1}
mkdir -p "$out"
sed "/^kernel void/,$ d" head.m > kernel.m
cat common.m >> kernel.m
sed -n "/^kernel void/,$ p" head.m >> kernel.m
cat kernel.m palace.m street.m stage.m dusk.m foot.m > light.metal
selection="${*:-all}"
shot(){
  if [[ "$selection" != all && " $selection " != *" $1 "* ]]; then return 0; fi
  first=$1; length=$2; img=plates/$3.png; alt=${4:-$img}
  echo "$first ... $((first+length-1))    $img"
  ./run "$img" "$alt" "$w" "$first" "$length" "$stride" | ffmpeg -nostdin -loglevel error -y -f rawvideo -pixel_format rgba -video_size "${w}x$((w*9/16))" -framerate 25 -i pipe:0 -pix_fmt rgb24 -threads 5 -compression_level 2 -start_number "$first" "$out/%03d.png"
}
shot 43 34 02
shot 77 22 04
shot 99 33 06
shot 187 22 10
shot 209 22 11
shot 231 17 12
shot 248 16 15
shot 264 11 16
shot 275 17 17
shot 292 16 18
shot 325 27 20
shot 352 11 21
shot 363 16 22
shot 379 22 27
shot 401 99 gulou
