#!/bin/bash
set -eo pipefail
cd "$(dirname "$0")"
S=../../cities/chongqing/stills
J=../jiang20
w=${W:-1920}; T=${DIR:-frames}; n=${STEP:-1}; mkdir -p "$T"
render(){
 if [ "$#" -lt 4 ]; then return 1; fi
 if [ "$focus" != all ] && [[ " $focus " != *" $1 "* ]]; then return; fi
 a=$1; len=$2; b=$3; k=$4
 if [ "${#k}" -lt 3 ];then k="$S/$k.png";fi
 echo "f $a ... $len"
 ./run "$S/$b.png" "$k" "$w" "$a" "$len" "$n" | ffmpeg -nostdin -nostats -v error -y -f rawvideo -pixel_format rgba -video_size "${w}x$((w*9/16))" -framerate 25 -i - -pix_fmt rgb24 -compression_level 2 -start_number "$a" "$T/%03d.png"
}
focus="${*:-all}"
render 0 42 01 "layers/swifts/%03d.png"
render 42 25 02 02
render 67 20 04 04
render 158 66 24 "$J/cross/layers/%03d.png"
render 224 33 18 17
render 257 11 11 11
render 268 9 12 12
render 277 7 13 13
render 284 6 15 15
render 290 19 14 14
render 309 9 19 "layers/mace/%03d.png"
render 318 27 27 27
render 345 37 30 28
