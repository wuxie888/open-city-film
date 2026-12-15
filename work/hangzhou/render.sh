#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
cat basis.m optics.m start.m shots.m foot.m > light.metal
if ! test -x run || test run.mm -nt run || test mote.hpp -nt run; then bash boot.sh;fi
w=${W:-1920}; out=${OUT:-frames}; stride=${STRIDE:-1}
mkdir -p "$out"
selection="${*:-all}"
shot(){
 if [[ "$selection" != all && " $selection " != *" $1 "* ]];then return 0;fi
 echo "$1 / $2   plate $3"
 ./run "plates/$3.png" "plates/${4:-$3}.png" "$w" "$1" "$2" "$stride" | ffmpeg -nostdin -v error -y -f rawvideo -pixel_format rgba -video_size "${w}x$((w*9/16))" -framerate 25 -i pipe:0 -pix_fmt rgb24 -threads 4 -compression_level 2 -start_number "$1" "$out/%03d.png"
}
python3 - <<'PY' > "$out/shotlist.txt"
import json
ls=json.load(open('plan.json'))['shots']
for (start,k,*_), (end,*_) in zip(ls,ls[1:]+[[500]]):print(start,end-start,f'{k:02}',{403:'lake',386:'lake',427:'29',234:'30'}.get(start,''))
PY
while read -r a n p aux;do shot "$a" "$n" "$p" "${aux:-$p}"; done < "$out/shotlist.txt"
