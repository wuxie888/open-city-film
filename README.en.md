<p align="center">
  <a href="https://wuxie888.github.io/open-city-film/?lang=en"><img src="docs/images/masthead.png" width="100%" alt="十城一弧 · Open City Film"></a>
</p>

<p align="center">
  <strong><a href="https://wuxie888.github.io/open-city-film/?lang=en">▶ Watch the films</a></strong>　 ·　 <a href="https://github.com/wuxie888/open-city-film/releases/download/v1.0.0/open-city-film-720p.mp4">Download · 03:20</a>　 ·　 <a href="https://github.com/wuxie888/open-city-film/releases/tag/v1.0.0">Get the assets</a>　 ·　 <a href="README.md">中文</a>
</p>

<p align="center">
  <a href="https://wuxie888.github.io/open-city-film/?lang=en"><img src="docs/images/reel.gif" width="100%" alt="A loop through ten cities, from a steel arch to a paper bridge and back"></a>
</p>

**Ten short films, twenty seconds each.** Look for the same curve in the red steel of Chongqing, the paper bridge in a Xi’an shadow play and the dome of an ice lantern in Harbin. Listen for a hoofbeat or a drop of rain just before the cut.

Watch the films, download a single city’s artwork and foley, or rebuild the animation with the included Metal source, bilingual titles and [Codex Skill](SKILL.md). All downloads are free.

## Choose a film

Select a frame to open the screening room. Turn on **Play next** to continue through Harbin. Each film also has a 1080p download and a separate asset pack in the [release](https://github.com/wuxie888/open-city-film/releases/tag/v1.0.0).

| [Chongqing](https://wuxie888.github.io/open-city-film/?lang=en#chongqing) | [Hangzhou](https://wuxie888.github.io/open-city-film/?lang=en#hangzhou) | [Xi’an](https://wuxie888.github.io/open-city-film/?lang=en#xian) | [Shanghai](https://wuxie888.github.io/open-city-film/?lang=en#shanghai) | [Chaoshan](https://wuxie888.github.io/open-city-film/?lang=en#chaoshan) |
|:---:|:---:|:---:|:---:|:---:|
| [![重庆](docs/images/chongqing-sm.jpg)](https://wuxie888.github.io/open-city-film/?lang=en#chongqing)<br>One Call Across the River | [![杭州](docs/images/hangzhou-sm.jpg)](https://wuxie888.github.io/open-city-film/?lang=en#hangzhou)<br>After Rain on West Lake | [![西安](docs/images/xian-sm.jpg)](https://wuxie888.github.io/open-city-film/?lang=en#xian)<br>Moonrise over Chang’an | [![上海](docs/images/shanghai-sm.jpg)](https://wuxie888.github.io/open-city-film/?lang=en#shanghai)<br>A Waltz on the Huangpu | [![潮汕](docs/images/chaoshan-sm.jpg)](https://wuxie888.github.io/open-city-film/?lang=en#chaoshan)<br>Tides at the Table |

| [Chengdu](https://wuxie888.github.io/open-city-film/?lang=en#chengdu) | [Beijing](https://wuxie888.github.io/open-city-film/?lang=en#beijing) | [Shenzhen](https://wuxie888.github.io/open-city-film/?lang=en#shenzhen) | [Dunhuang](https://wuxie888.github.io/open-city-film/?lang=en#dunhuang) | [Harbin](https://wuxie888.github.io/open-city-film/?lang=en#harbin) |
|:---:|:---:|:---:|:---:|:---:|
| [![成都](docs/images/chengdu-sm.jpg)](https://wuxie888.github.io/open-city-film/?lang=en#chengdu)<br>A Chair for You | [![北京](docs/images/beijing-sm.jpg)](https://wuxie888.github.io/open-city-film/?lang=en#beijing)<br>The Drum Tower Calls | [![深圳](docs/images/shenzhen-sm.jpg)](https://wuxie888.github.io/open-city-film/?lang=en#shenzhen)<br>Rising Tide | [![敦煌](docs/images/dunhuang-sm.jpg)](https://wuxie888.github.io/open-city-film/?lang=en#dunhuang)<br>A Grain of Colour | [![哈尔滨](docs/images/harbin-sm.jpg)](https://wuxie888.github.io/open-city-film/?lang=en#harbin)<br>A Lamp on the Songhua |

## Start with Chongqing

On any platform, download the [finished film](https://github.com/wuxie888/open-city-film/releases/download/v1.0.0/chongqing.mp4) or unzip the [artwork and sound effects](https://github.com/wuxie888/open-city-film/releases/download/v1.0.0/assets-chongqing.zip) to edit the PNGs and `effects.wav` in your own timeline.

Rendering from source requires a Metal-capable Mac, Xcode Command Line Tools, Python 3.9+, curl, FFmpeg with libass and libx264, and ffprobe. Allow about 5 GB of temporary space per render. Titles use Songti SC and Baskerville.

```sh
git clone --depth 1 https://github.com/wuxie888/open-city-film.git
cd open-city-film
python3 scripts/assets.py chongqing
python3 scripts/render.py chongqing --out exports/chongqing.mp4
```

The installer checks the archive and each extracted file against [assets.json](assets.json). The renderer writes a new 1080p H.264 film at 25 fps with stereo foley and bilingual titles. Choose a new output name for each run.

<details>
<summary>Clone only the production files and skip the web previews</summary>

```sh
git clone --filter=blob:none --sparse --depth 1 https://github.com/wuxie888/open-city-film.git
cd open-city-film
git sparse-checkout set scripts work tests
python3 scripts/assets.py chongqing
python3 scripts/render.py chongqing --out exports/chongqing.mp4
```

</details>

| Task | Command |
| --- | --- |
| See available cities and sizes | `python3 scripts/assets.py --list` |
| Fetch all ten packs | `python3 scripts/assets.py --all` |
| Install a downloaded ZIP | `python3 scripts/assets.py xian --archive ~/Downloads/assets-xian.zip` |
| Check local assets | `python3 scripts/assets.py xian --check` |
| Mix a track you can use | `python3 scripts/render.py chongqing --music my-track.wav --out exports/remix.mp4` |

Edit the relevant `titles.ass` before rendering. The [production guide in Chinese](GUIDE.md) maps every city to its directory. For a Codex installation, clone into an unused `~/.agents/skills/open-city-film` directory and open a new session. Try “Use $open-city-film to render Xi’an with bilingual titles and foley in the current directory.”

## Inside one cut

<p align="center">
  <img width="32%" src="docs/images/xian-251.jpg" alt="皮影马 · Shadow horse">
  <img width="32%" src="docs/images/xian-274.jpg" alt="油泼辣子 · Chilli oil">
  <img width="32%" src="docs/images/xian-423.jpg" alt="城楼月色 · Moonrise">
</p>

In [Moonrise over Chang’an](https://wuxie888.github.io/open-city-film/?lang=en#xian), the horse steps onto the bridge at frame 232. Its last hoofbeat lands at 256. Seven frames later the cut reveals crushed chillies. Hot oil crackles at frame 272. At 381 the arch returns in the rising moon.

Open [Xi’an’s timeline](work/xian/plan.json). The `shots` array marks cuts, `accents` cues motion and sound, and `titles` sets the captions. Each frame lasts 40 ms. Adding your own music leaves the edit points in place.

## Credits and contributions

Code and documentation are [MIT](LICENSE). Visuals and synthesized foley are [CC BY 4.0](MEDIA.md) to the extent the contributors hold rights. These are AI-generated scenes with programmed motion. Architectural details may differ from the actual landmarks. The release excludes backing music, system fonts and source 3D scenes.

> Example credit　[Open City Film contributors](https://github.com/wuxie888/open-city-film), *Open City Film*, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Recut with a new soundtrack.

[Suggest a city, contribute a fix or show a remix.](CONTRIBUTING.md)
