# 制作与改编

## 环境

推荐使用支持 Metal 的 Mac，在终端运行以下检查。Python 脚本只用标准库。

```sh
xcode-select -p
python3 --version
ffmpeg -hide_banner -filters | grep ' ass '
ffmpeg -hide_banner -encoders | grep libx264
ffprobe -version
```

需要 Xcode 命令行工具、Python 3.9 或更高版本、curl、FFmpeg 和 ffprobe。若缺少字幕滤镜，请换用编译时启用 libass 的 FFmpeg。中文用 Songti SC，英文用 Baskerville。字体未随包分发。每部建议预留 5 GB 临时空间。

## 只取需要的城市

```sh
python3 scripts/assets.py --list
python3 scripts/assets.py chongqing
python3 scripts/assets.py 重庆 --check
python3 scripts/render.py 重庆 --out "exports/一呼过江.mp4"
```

如果下载中断，可从[发行页](https://github.com/wuxie888/open-city-film/releases/tag/v1.0.0) 手动下载对应 ZIP。完整性检查基于仓库的 [assets.json](assets.json)，先检查压缩包，再核对每个文件。离线安装也使用同一份清单。

```sh
python3 scripts/assets.py 重庆 --archive ~/Downloads/assets-chongqing.zip
```

用 `python3 scripts/assets.py --all` 一次下载十城。已存在的改动会保留。如需还原，请将提示中列出的改动文件另存到其他目录，再运行下载命令。

## 换音乐、改字幕

```sh
python3 scripts/render.py 杭州 --music "/path/to/your-track.wav" --out "exports/湖上初晴.mp4"
```

使用第一条音轨，从头取至多 20 秒，增益为 0.55，最后半秒淡出。短曲播完后保留拟音。替换音乐会沿用原剪辑，建议先按时间表编辑节奏。输出为 H.264，1920 × 1080，25 fps，AAC 48 kHz 立体声。

| 城市 | 标识 | 原画及脚本目录 |
|---|---|---|
| 重庆 · 一呼过江 | chongqing | work/cq-real，另用 cities/chongqing/stills 和 work/jiang20 |
| 上海 · 浦江圆舞曲 | shanghai | work/sh-real |
| 敦煌 · 沙中一色 | dunhuang | work/dh-real |
| 北京 · 鼓楼听京 | beijing | work/bj-real |
| 成都 · 留把竹椅 | chengdu | work/chengdu |
| 潮汕 · 潮声入席 | chaoshan | work/chaoshan |
| 杭州 · 湖上初晴 | hangzhou | work/hangzhou |
| 深圳 · 潮起鹏城 | shenzhen | work/shenzhen |
| 西安 · 长安月出 | xian | work/xian |
| 哈尔滨 · 江心一盏灯 | harbin | work/harbin |

每城的 effects.wav 从第 0 帧开始。修改双语字卡可以直接编辑 titles.ass，渲染脚本会读取当前版本。重庆、上海、敦煌、北京用 titles.py 控制字幕，其他六城用 plan.json 的 titles 字段，依次为起帧、结束帧（不含）、中文、英文、纵坐标、深色字开关及可选横坐标。每帧 40 毫秒。

从源数据重新生成字幕会覆盖手改的 ASS。以哈尔滨为例，备份字幕后执行 `python3 scripts/release.py harbin`。

## 无字画面

进入相应城市的 work 子目录。重庆、上海、敦煌、北京运行 `bash reproduce.sh frames`，另外六座运行 `bash render.sh`。这些底层脚本会在本地生成或覆盖中间文件。将 frames/000.png 到 499.png 按 25 帧/秒导入剪辑软件。部分镜头使用相对软链接，搬运帧序列时需要复制所指向的实际文件。

重庆的部分索道、鸟群、锣槌和上海的江鸥使用预渲染透明图层。对应图层包含在城市包内，原始三维建模场景未包含在内。生成画面中的地标、街景与器物有艺术化处理。
