# 资源规范

当前资源采用青蓝、石灰和铜色的像素风。地形、人物部件、道具、界面和部分特效使用 Kenney CC0 素材，经裁切、拼装和调色适配。特殊道具、武器手持图、技能图标、首领轮廓和部分特效补了原创像素图。音效由 Kenney 三个音效包整理，26 个音乐事件对应 6 首新制作的原创循环配乐。

[Kenney 素材包索引](licenses/kenney.json) · [各包授权存档](licenses/kenney/) · [图片构建脚本](../tools/assets/build_theme.py) · [音频构建脚本](../tools/assets/build_audio.py)

| 目录 | 使用方与约定 |
|---|---|
| placeholder/characters、placeholder/monsters | 按职业或怪物 ID 加载。脚底为角色锚点，姿态图沿用对应画布尺寸。碰撞半径由角色配置管理。 |
| placeholder/weapons | 武器节点按配置的握点显示。替换时保持手持方向和纹理画布。 |
| tiles | 常规图集是 256×512 像素，共 8 列、16 行。Kenney 16×16 的图块经最近邻放大到 32×32，再按地面、过渡、墙顶、墙面、投影和低地重排。焦土首领场地图集为 256×384，编辑器逻辑图集为 160×32。 |
| ui、icons | 界面按文件名查找九宫格、按钮和装备图标。保留正常、悬停、按下、禁用的差异。道具为 16×16，技能为 32×32。 |
| fx、quest | 动画条保持单帧宽高、帧数和排列方式，任务物件匹配现有脚底或中心锚点。 |
| sfx、music | 音效采用 44.1 kHz 单声道 Ogg，按原事件 ID 和变体编号加载。配乐为立体声 Ogg，通过 music/tracks.json 映射事件并循环播放。 |

现行 PNG 与音频共 8,387,776 字节（约 8.00 MiB），比替换前减少 90.8%。传送点沿用 64×64 画布，采用青色符文环。法球分别提供 16×16 背包图标和 9×9 手持贴图。

Web 界面使用 Gotdot Sans SC。它基于 Noto Sans SC 的常规字重，保留了项目使用的字符和 GB2312 常用字，按 SIL Open Font License 1.1 分发。[字体上游](https://github.com/google/fonts/tree/2894aab31764f10f29c421bdfd2340d3b382d384/ofl/notosanssc) · [授权文本](licenses/gotdot-sans-sc-ofl.txt)

`assets_original_backup/` 是本地素材备份，已加入 Git 忽略规则。运行项目使用仓库中的 `assets/`。地图按 32 像素网格计算通行和导航。

持有本地备份时，可运行 `python tools/assets/check_theme.py assets_original_backup/assets assets` 对比资源。图形与玩法验证用 PowerShell 运行 `./tests/run.ps1 -All -Render`。

