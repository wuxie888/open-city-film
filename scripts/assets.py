"""Fetch pinned release assets. No dependencies beyond Python 3 and curl."""
import argparse
import hashlib
import json
import shutil
import subprocess
import tempfile
import zipfile
from pathlib import Path

from render import ROOT, CITIES

MANIFEST = json.loads((ROOT / 'assets.json').read_text(encoding='utf-8'))
BASE = 'https://github.com/wuxie888/open-city-film/releases/download/' + MANIFEST['tag']


def digest(p):
    sha = hashlib.sha256()
    with p.open('rb') as f:
        for part in iter(lambda: f.read(1 << 20), b''):
            sha.update(part)
    return sha.hexdigest()


def destination(root, name):
    p = root / name
    if not name.endswith(('.png', '.wav')) or p.resolve() != p or root not in p.parents:
        raise ValueError('素材路径异常 ' + name)
    return p


def inspect(root, files):
    missing, changed = [], []
    for name, expected in files.items():
        p = destination(root, name)
        if not p.exists():
            missing.append(name)
        elif not p.is_file() or digest(p) != expected:
            changed.append(name)
    return missing, changed


def unpack(archive, info, root):
    """Validate everything in staging before installing any missing file."""
    if archive.stat().st_size != info['bytes'] or digest(archive) != info['sha256']:
        raise ValueError('压缩包校验失败，请下载对应版本。')
    with tempfile.TemporaryDirectory(dir=root) as tmp, zipfile.ZipFile(archive) as z:
        stage = Path(tmp).resolve()
        members = z.namelist()
        if sorted(members) != sorted(info['files']):
            raise ValueError('压缩包与文件清单不符。')
        for name in members:
            path = destination(stage, name)
            path.parent.mkdir(exist_ok=True, parents=True)
            with z.open(name) as src, path.open('xb') as out:
                shutil.copyfileobj(src, out)
            if digest(path) != info['files'][name]:
                raise ValueError('校验失败 ' + name)
        for name in members:
            target = destination(root, name)
            if not target.exists():
                target.parent.mkdir(exist_ok=True, parents=True)
                (stage / name).replace(target)


def install(slug, check=False, archive=None):
    info = MANIFEST['cities'][slug]
    missing, changed = inspect(ROOT, info['files'])
    if changed:
        print(slug, '已保留本地修改，请先移走需要还原的文件', *changed, sep='\n')
        return False
    if missing and check:
        print(slug, '缺少', len(missing), '个文件')
        return False
    if missing:
        with tempfile.TemporaryDirectory() as scratch:
            if not archive:
                archive = Path(scratch) / info['archive']
                url = BASE + '/' + info['archive']
                print('下载', url, flush=True)
                subprocess.run(['curl', '-fL', '--proto', '=https', '--retry', '3',
                                '--connect-timeout', '25', '--progress-bar', '-o', archive, url],
                               check=True)
            unpack(archive, info, ROOT)
    print(CITIES[slug][0], '✓', len(info['files']), '个素材已校验')
    return True


def main():
    parser = argparse.ArgumentParser(description='下载单城素材，或离线校验已有文件。保留本地改动。')
    parser.add_argument('city', nargs='?', help='城市中文名或拼音，例如 杭州 或 hangzhou')
    parser.add_argument('--all', action='store_true', help='处理全部城市')
    parser.add_argument('--list', action='store_true', help='列出下载大小')
    parser.add_argument('--check', action='store_true', help='仅检查本地文件')
    parser.add_argument('--archive', type=Path, help='使用单城 ZIP 离线安装')
    args = parser.parse_args()
    if args.list:
        for k, (cn, _) in CITIES.items():
            print(cn, k, round(MANIFEST['cities'][k]['bytes'] / 1048576, 1), 'MiB')
        return
    if args.all == bool(args.city) or (args.archive and (args.all or args.check)):
        parser.error('请选择一个城市或 --all。--archive 只支持单城安装。')
    selected = [k for k, (cn, _) in CITIES.items() if args.all or args.city in (k, cn)]
    if not selected:
        parser.error('未知城市，请运行 --list')
    try:
        return 0 if all(install(k, args.check, args.archive) for k in selected) else 1
    except (ValueError, OSError, zipfile.BadZipFile, subprocess.CalledProcessError) as e:
        parser.exit(1, f'{e}\n也可以从 {BASE.replace("/download/", "/tag/")} 手动下载 ZIP 并用 --archive 安装。\n')


if __name__ == '__main__':
    raise SystemExit(main())
