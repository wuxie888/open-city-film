"""Offline 20-second renders. All generated intermediates stay in a private scratch tree."""
import argparse, json, os, platform, shutil, subprocess, sys, tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CITIES = {
    'chongqing': ('重庆','cq-real'), 'dunhuang': ('敦煌','dh-real'),
    'shanghai': ('上海','sh-real'), 'beijing': ('北京','bj-real'),
    'chengdu': ('成都','chengdu'), 'chaoshan': ('潮汕','chaoshan'),
    'xian': ('西安','xian'), 'harbin': ('哈尔滨','harbin'),
    'hangzhou': ('杭州','hangzhou'), 'shenzhen': ('深圳','shenzhen')
}
GRADE = ('scale=in_range=pc:out_range=tv:out_color_matrix=bt709,format=yuv444p,'
         'eq=saturation=1.027:contrast=1.009,unsharp=5:5:0.186:3:3:0,noise=c0s=2:c0f=t+u,'
         'ass=titles.ass,format=yuv420p')

def check(video):
    raw = subprocess.check_output(['ffprobe','-v','error','-of','json','-show_streams',video])
    streams = json.loads(raw)['streams']
    v,a = streams
    if not (v['codec_name']=='h264' and v['width']==1920 and v['height']==1080
            and v['nb_frames']=='500' and v['avg_frame_rate']=='25/1'
            and a['channels']==2 and a['sample_rate']=='48000'
            and all(abs(float(s['duration'])-20)<.03 for s in streams)):
        raise SystemExit('成片规格异常，请检查 FFmpeg 输出。')

def render(key, out, music):
    label, code = CITIES[key]
    manifest = json.loads((ROOT / 'assets.json').read_text(encoding='utf-8'))
    if any(not (ROOT / rel).is_file() for rel in manifest['cities'][key]['files']):
        raise SystemExit(f'缺少{label}素材。请先运行 python3 scripts/assets.py {key}')
    out.parent.mkdir(exist_ok=True,parents=True)
    if out.exists() or out.suffix.lower()!='.mp4':
        raise SystemExit('请用 --out 指定新的 MP4 文件名，已有文件会保留。')
    if platform.system()!='Darwin':
        raise SystemExit('渲染需要支持 Metal 的 Mac。')
    for app in ('ffmpeg','ffprobe','clang++','python3','bash','zsh'):
        if not shutil.which(app):
            raise SystemExit('缺少命令 '+app)
    filters = subprocess.check_output(['ffmpeg','-hide_banner','-filters'],text=True)
    if ' ass ' not in filters:
        raise SystemExit('需要启用 libass 的 FFmpeg。')
    if music:
        if not music.is_file():
            raise SystemExit('找不到本地配乐。')
        track = subprocess.check_output(['ffprobe','-v','error','-select_streams','a:0',
            '-show_entries','stream=codec_type','-of','csv=p=0',music])
        if track.strip()!=b'audio':
            raise SystemExit('指定文件中找不到音频。')
    with tempfile.TemporaryDirectory(prefix='.city-',dir=out.parent) as tmp:
        stage = Path(tmp)
        city = stage/'work'/code
        shutil.copytree(ROOT/'work'/code,city)
        if key=='chongqing':
            for rel in ['cities/chongqing/stills','work/jiang20']:
                shutil.copytree(ROOT/rel,stage/rel)
        env = dict(os.environ,W='1920',STRIDE='1',STEP='1',OUT='frames',PREVIEW='0')
        script = ['bash','reproduce.sh','frames'] if (city/'reproduce.sh').exists() else ['bash','render.sh']
        subprocess.run(script,cwd=city,env=env,check=True)
        for n in range(500):
            path = city/'frames'/f'{n:03d}.png'
            with path.open('rb') as frame:
                if frame.read(26)[16:24]!=bytes.fromhex('0000078000000438'):
                    raise SystemExit(f'第 {n} 帧尺寸异常。')
        video = stage/'movie.mp4'
        cmd = ['ffmpeg','-nostdin','-v','error','-xerror','-framerate','25','-start_number','0',
               '-i','frames/%03d.png','-i','effects.wav']
        if music:
            graph = ('[2:a:0]aresample=48000,aformat=channel_layouts=stereo,asetpts=PTS-STARTPTS,'
                     'atrim=duration=20,afade=t=out:st=19.5:d=0.5,volume=0.55[bg];'
                     '[1:a][bg]amix=inputs=2:duration=first:normalize=0,'
                     'alimiter=limit=0.87:level=false:latency=true[sum]')
            cmd += ['-i',music,'-filter_complex',graph]
        cmd += ['-map','0:v:0','-map','[sum]' if music else '1:a:0','-map_metadata','-1',
                '-vf',GRADE,'-c:v','libx264','-preset','fast','-crf','14','-threads','6','-g','50',
                '-colorspace','bt709','-color_primaries','bt709','-color_trc','bt709',
                '-c:a','aac','-b:a','320k','-ar','48000','-ac','2','-t','20',
                '-metadata','title=十城一弧 · '+label,'-metadata','artist=Open City Film contributors',
                '-metadata','comment=CC BY 4.0 https://creativecommons.org/licenses/by/4.0/ (visuals and foley)',
                '-movflags','+faststart',video]
        subprocess.run(cmd,cwd=city,check=True)
        check(video)
        video.rename(out)
    print(out)

if __name__=='__main__':
    parser = argparse.ArgumentParser(description='十城一弧 · 中英双语 · 纯拟音或自有配乐')
    parser.add_argument('city',nargs='?',help='城市中文名或拼音')
    parser.add_argument('--music',type=Path,help='自有背景音乐文件')
    parser.add_argument('--out',type=Path,help='新的 MP4 输出路径')
    parser.add_argument('--list',action='store_true',help='列出城市')
    args = parser.parse_args()
    if args.list:
        for slug,(city,code) in CITIES.items():
            print(slug,city,'work/'+code)
    else:
        key = next((k for k,(label,_) in CITIES.items() if args.city in [k,label]),None)
        if not key:
            parser.error('用 --list 查看可用城市。')
        output = args.out or Path('exports')/(key+('-mix' if args.music else '')+'.mp4')
        render(key,output.expanduser().resolve(),args.music.expanduser().resolve() if args.music else None)
