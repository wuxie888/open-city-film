# 一起剪下一座城 · Contributing

## 提议一座城市

在 [Issues](https://github.com/wuxie888/open-city-film/issues/new/choose) 里留一个镜头就好。写下本地人认得的物件、它发出的声音，以及它能接到哪里。比如，杭州红伞的边沿落下一滴雨，下一镜水珠从荷叶上滚过去。如果带图，请标明作者、出处和使用范围。

## 改一支片子

1. Fork 后新建分支。用 `python3 scripts/assets.py --list` 选一座城，只下载需要的部分。
2. 按 [制作说明](GUIDE.md) 调整画面、字卡或拟音。若动作或切点改变，请同步核对字幕进出与声音落点。
3. 运行 `python3 -m unittest discover -s tests`。改了放映页时，在仓库根目录运行 `python3 -m http.server --directory docs --bind 127.0.0.1 8000`，访问 [本地放映页](http://127.0.0.1:8000/)，尝试手机宽度、中英文切换、连续播放和深链接。
4. 说明你改了哪几帧，贴上有权公开的前后对比图。若未在 Mac 上实际渲染，请写明。大体积素材改动可先通过 Issue 讨论，避免把导出文件和临时帧传入 Git。

代码、文档按 [MIT](LICENSE) 提交，画面与合成拟音按 [CC BY 4.0](MEDIA.md) 署名。请注明新增素材的来源与许可，勿上传密钥、个人路径、无权再分发的音乐或字体。

## English

[Pitch a city](https://github.com/wuxie888/open-city-film/issues/new/choose) with a familiar local object, the sound it makes and the next shot it suggests. For a fix, include the city, frame numbers and a small before/after example. Report which parts you actually rendered.

Run `python3 -m unittest discover -s tests` for offline checks. To test the screening room locally, use `python3 -m http.server --directory docs --bind 127.0.0.1 8000`. Check the language switch, deep links and continuous playback on wide and narrow screens.

Code and documentation are MIT. Credit the authors and record the source and license of new media. Only submit media you can share under CC BY 4.0. Keep private paths, credentials, temporary frames and personal music out of the repository.
