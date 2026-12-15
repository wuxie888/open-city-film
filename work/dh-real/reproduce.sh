#!/bin/bash
# Rebuild all shots offline on a Mac with Metal.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p frames view
bash boot.sh
bash caravan/run.sh
bash render.sh
bash ribbon/run.sh
bash join.sh
python3 - <<'PY'
from pathlib import Path
for f in range(500):
 path=Path('frames')/f'{f:03}.png'
 if not path.is_file() or path.stat().st_size<2048:
  raise SystemExit(f'Missing frame {path}')
print('500/500 clean frames')
PY
