#!/bin/zsh
set -e -o pipefail
cd "$0:h"
mkdir -p out
if [[ ! -x ../../jiang20/play ]];then
  clang++ -fobjc-arc -O3 -framework Metal -framework Foundation -framework CoreGraphics -framework ImageIO ../../jiang20/play.mm -o play
  play=./play
else
  play=../../jiang20/play
fi
"$play" cab.metal ../../../cities/chongqing/stills/09.png 0 0 1920 22 | ffmpeg -loglevel error -y -f rawvideo -pixel_format rgba -video_size 1920x1080 -framerate 25 -i - -pix_fmt rgb24 -compression_level 2 -start_number 0 out/%03d.png
ffmpeg -loglevel error -y -i out/%03d.png -vf "select='eq(n,0)+eq(n,10)+eq(n,21)',scale=608:342,tile=1x3" -frames:v 1 preview.png
ffmpeg -loglevel error -y -i out/%03d.png -vf "select='eq(n,0)+eq(n,10)+eq(n,21)',crop=1080:232:786:474,tile=1x3" -frames:v 1 detail.png
