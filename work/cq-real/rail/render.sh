#!/bin/zsh
set -eo pipefail
cd "${0:a:h}"
frames=${1:-49}
stride=${2:-1}
prefix=${3:-out/}
../../jiang20/play rail.metal ../../../cities/chongqing/stills/08.png "$stride" 0 1920 "$frames" | ffmpeg -nostdin -v error -y -f rawvideo -pixel_format rgba -video_size 1920x1080 -framerate 25 -i pipe:0 -pix_fmt rgb24 -compression_level 2 -threads 5 -start_number 0 "${prefix}%03d.png"
