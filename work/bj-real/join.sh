#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
python3 - <<'PY'
from pathlib import Path
root=Path('frames')
root.mkdir(exist_ok=True)
for part,first,count,offset in [('drums',0,43,0),('pigeons',132,55,0),('drums',308,17,308)]:
    for i in range(count):
        name=root/f'{first+i:03d}.png'
        if part=="pigeons":
            if name.is_symlink(): name.unlink()
            continue
        target=Path('..')/part/'out'/f'{offset+i:03d}.png'
        if name.is_symlink() and name.readlink()==target:continue
        if name.is_symlink(): name.unlink()
        name.symlink_to(target)
PY
# Use the same RGB24 PNG pixel format throughout, so video filters never restart.
test "$(find pigeons/out -name '[0-9][0-9][0-9].png' | wc -l)" -eq 55
ffmpeg -nostdin -loglevel error -xerror -y -framerate 25 -start_number 0 -i 'pigeons/out/%03d.png' -frames:v 55 -pix_fmt rgb24 -threads 5 -compression_level 2 -start_number 132 'frames/%03d.png'
