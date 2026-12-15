<p align="center">
  <a href="https://wuxie888.github.io/open-city-film/"><img src="docs/images/masthead.png" width="100%" alt="十城一弧 · Open City Film"></a>
</p>

<p align="center">
  <strong><a href="https://wuxie888.github.io/open-city-film/">▶ 在线放映</a></strong>　 ·　 <a href="https://github.com/wuxie888/open-city-film/releases/download/v1.0.0/open-city-film-720p.mp4">下载合辑 · 03:20</a>　 ·　 <a href="https://github.com/wuxie888/open-city-film/releases/tag/v1.0.0">十城素材</a>　 ·　 <a href="README.en.md">English</a>
</p>

<p align="center">
  <a href="https://wuxie888.github.io/open-city-film/"><img src="docs/images/reel.gif" width="100%" alt="从重庆的红桥出发，穿过十座城，借一座皮影桥回到江上"></a>
</p>

**十座城，每座二十秒。** 朝天门的红桥、西安皮影戏里的小桥、松花江上的冰灯，都有一道相似的弧。我们拿它来接镜头，再让一声马蹄、一滴雨、一记鼓点决定什么时候切。

这里有可以直接看的十部短片，也有重剪它们需要的原画、拟音、双语字卡、动画源码和 [Codex Skill](SKILL.md)。全部免费下载。

## 选一座城

点画面进入放映页。开启连播，可以从选中的城市一直看到哈尔滨。[发行页](https://github.com/wuxie888/open-city-film/releases/tag/v1.0.0)有每城的 1080p 单片和独立素材包。

| [重庆](https://wuxie888.github.io/open-city-film/#chongqing) | [杭州](https://wuxie888.github.io/open-city-film/#hangzhou) | [西安](https://wuxie888.github.io/open-city-film/#xian) | [上海](https://wuxie888.github.io/open-city-film/#shanghai) | [潮汕](https://wuxie888.github.io/open-city-film/#chaoshan) |
|:---:|:---:|:---:|:---:|:---:|
| [![重庆](docs/images/chongqing-sm.jpg)](https://wuxie888.github.io/open-city-film/#chongqing)<br>一呼过江 | [![杭州](docs/images/hangzhou-sm.jpg)](https://wuxie888.github.io/open-city-film/#hangzhou)<br>湖上初晴 | [![西安](docs/images/xian-sm.jpg)](https://wuxie888.github.io/open-city-film/#xian)<br>长安月出 | [![上海](docs/images/shanghai-sm.jpg)](https://wuxie888.github.io/open-city-film/#shanghai)<br>浦江圆舞曲 | [![潮汕](docs/images/chaoshan-sm.jpg)](https://wuxie888.github.io/open-city-film/#chaoshan)<br>潮声入席 |

| [成都](https://wuxie888.github.io/open-city-film/#chengdu) | [北京](https://wuxie888.github.io/open-city-film/#beijing) | [深圳](https://wuxie888.github.io/open-city-film/#shenzhen) | [敦煌](https://wuxie888.github.io/open-city-film/#dunhuang) | [哈尔滨](https://wuxie888.github.io/open-city-film/#harbin) |
|:---:|:---:|:---:|:---:|:---:|
| [![成都](docs/images/chengdu-sm.jpg)](https://wuxie888.github.io/open-city-film/#chengdu)<br>留把竹椅 | [![北京](docs/images/beijing-sm.jpg)](https://wuxie888.github.io/open-city-film/#beijing)<br>鼓楼听京 | [![深圳](docs/images/shenzhen-sm.jpg)](https://wuxie888.github.io/open-city-film/#shenzhen)<br>潮起鹏城 | [![敦煌](docs/images/dunhuang-sm.jpg)](https://wuxie888.github.io/open-city-film/#dunhuang)<br>沙中一色 | [![哈尔滨](docs/images/harbin-sm.jpg)](https://wuxie888.github.io/open-city-film/#harbin)<br>江心一盏灯 |

## 从重庆开始

想直接剪片，可以下载 [重庆成片](https://github.com/wuxie888/open-city-film/releases/download/v1.0.0/chongqing.mp4) 或 [原画与拟音](https://github.com/wuxie888/open-city-film/releases/download/v1.0.0/assets-chongqing.zip)。解压后可以单独使用 PNG 和 `effects.wav`。网页播放和素材下载不限系统。

要从源码重新渲染，准备一台支持 Metal 的 Mac，安装 Xcode 命令行工具、Python 3.9+、curl，以及带 libass 和 libx264 的 FFmpeg 和 ffprobe。详见[环境检查](GUIDE.md#环境)。

```sh
git clone --depth 1 https://github.com/wuxie888/open-city-film.git
cd open-city-film
python3 scripts/assets.py 重庆
python3 scripts/render.py 重庆 --out exports/一呼过江.mp4
```

输出是带中英字卡和拟音的 1080p、25 fps 短片。下载器会核对压缩包和每个素材的 SHA-256。再次运行时，请给新片取一个新文件名。

<details>
<summary>只需要渲染工程，想跳过网页预览视频？</summary>

```sh
git clone --filter=blob:none --sparse --depth 1 https://github.com/wuxie888/open-city-film.git
cd open-city-film
git sparse-checkout set scripts work tests
python3 scripts/assets.py chongqing
python3 scripts/render.py chongqing --out exports/chongqing.mp4
```

</details>

| 想做的事 | 入口 |
| --- | --- |
| 只下某一城 | `python3 scripts/assets.py --list` 查看拼音标识和体积，支持中文名 |
| 下载全部 345 份素材 | `python3 scripts/assets.py --all` |
| 换上自己的音乐 | `python3 scripts/render.py 重庆 --music my-track.wav --out exports/remix.mp4` |
| 改字幕、导出无字帧 | [制作与改编](GUIDE.md#换音乐改字幕) |
| 用 Codex 操作 | [查看 Skill](SKILL.md) 或按下方说明安装 |

<details>
<summary>安装为 Codex Skill</summary>

目标目录空缺时运行下列命令，然后新开一个会话。与上面的普通克隆任选一种即可。

```sh
git clone --depth 1 https://github.com/wuxie888/open-city-film.git ~/.agents/skills/open-city-film
```

试试对 Codex 说「用 $open-city-film 下载西安的素材，把《长安月出》导出到当前目录，保留双语字幕和拟音。」

</details>

## 一次转场，拆开看

<p align="center">
  <img width="32%" src="docs/images/xian-251.jpg" alt="皮影马 · Shadow horse">
  <img width="32%" src="docs/images/xian-274.jpg" alt="油泼辣子 · Chilli oil">
  <img width="32%" src="docs/images/xian-423.jpg" alt="城楼月色 · Moonrise">
</p>

[西安《长安月出》](https://wuxie888.github.io/open-city-film/#xian)里，第 232 帧，皮影马登上桥。第 256 帧，最后一声蹄响。再过 7 帧，切到红辣子，热油在第 272 帧炸响。到第 381 帧，桥背的弧线又在月亮上出现了。

打开 [西安分镜](work/xian/plan.json)，`shots` 记录切点，`accents` 标记动作与声音，`titles` 记录字卡。每帧 40 毫秒。换配乐会混入新的音轨，原有切点保持不变。

## 署名与参与

代码与文档采用 [MIT](LICENSE)，画面和合成拟音采用 [CC BY 4.0](MEDIA.md)。原画由 AI 生成，经程序动画合成，地标细节有艺术化处理。公开版保留独立拟音，不含背景音乐、系统字体和原始三维建模工程。

> 署名示例　《十城一弧》· [Open City Film contributors](https://github.com/wuxie888/open-city-film) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) · 已重新剪辑并替换音轨

欢迎[提议下一座城](CONTRIBUTING.md)、修正地标细节，或分享你剪出的版本。
