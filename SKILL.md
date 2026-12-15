---
name: open-city-film
description: Render, recut or rescore the ten Open City Film shorts on a Metal-capable Mac. Use for 十城一弧, 双语城市短片, changing the local soundtrack, exporting clean frames or restoring a city’s plates and foley.
---

# 十城一弧

从本文件所在目录定位脚本。把输出放到用户指定的工作目录。不要用同名文件覆盖已有成片。

1. 运行 `python3 scripts/render.py --list` 确认城市名。可用中文名或拼音。
2. 用 `python3 scripts/assets.py 杭州 --check` 核对本机素材。若提示缺失，运行 `python3 scripts/assets.py 杭州` 从公开发行版取回这一城的文件。已有压缩包时指定 `--archive /path/to/assets-hangzhou.zip`。保留用户改动。
3. 执行 `python3 scripts/render.py 杭州 --out /path/to/hangzhou.mp4`。默认为双语字幕与独立拟音。用户提供有权使用的音乐时可加 `--music /path/to/track.wav`。该选项混音，不改变切点。
4. 修改字幕时编辑该城目录中的 `titles.ass`。从时间表重建字幕前请另存已有改动。调整动作时同步检查拟音与字幕。参见 [制作说明](GUIDE.md)。
5. 确认导出无报错，抽查开场、运动转场、片名和音轨，再交付成片路径和实际验证范围。

仅需原画或声音时，直接提供对应 PNG、effects.wav 和署名说明。作品使用生成原画与程序动画。分发时附 [MEDIA.md](MEDIA.md)，说明改动。渲染依赖支持 Metal 的 Mac、Xcode 命令行工具、Python 3.9+、带 libass 与 libx264 的 FFmpeg 和 ffprobe。
