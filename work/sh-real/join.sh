#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
python3 - <<'PY'
from pathlib import Path
root=Path('frames')
root.mkdir(exist_ok=True)
for part,first,count in [('clock',0,60),('finale',413,87)]:
    for i in range(count):
        name=root/f'{first+i:03d}.png'
        target=Path('..')/part/'out'/f'{i:03d}.png'
        if name.is_symlink() and name.readlink()==target:continue
        if name.is_symlink(): name.unlink()
        name.symlink_to(target)
PY
