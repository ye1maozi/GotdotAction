# Godot Action RPG Kit

项目使用 Godot 4.8 标准版和 GDScript。双击 [Play.cmd](Play.cmd) 或在编辑器导入 [project.godot](project.godot) 后按 F5。默认进入 [主场景](game/main/main.tscn)，首次启动会导入本地素材。运行与存档均独立于 PixelDarkGod。

[系统与公式](docs/SYSTEMS.md) · [可搜索图鉴](docs/index.html) · [数据表](docs/CATALOG.md) · [源码索引](docs/CODE.md) · [框架调用关系](docs/STRUCTURE.md) · [开发规范](docs/STANDARDS.md) · [资源规范](assets/README.md) · [工程验收](docs/CAPABILITY.md)

## 框架复用

[framework/](framework/) 有 27 个模块，均由主游戏加载或继承。移植时可从[调用表及接入方法](docs/STRUCTURE.md)选择模块。受伤结算、独立命中上下文、统一效果、技能执行、事件触发与限次、属性汇总、换装、加点、词缀、物品转移、保底、任务事件和进度的独立调用示例见 [tests/core.gd](tests/core.gd)。职业、装备表、任务奖励、地图事件和 UI 放在游戏层。

[角色会话](game/core/character_session.gd) 持有角色资料、技能等级、背包、商店和任务日志。每个 World 拥有独立的 [Combat](game/combat/combat.gd)，通过 player.combat 查询本场目标。接入同类项目时，可先看[开发规范](docs/STANDARDS.md)中的效果计时、技能执行、任务事件和会话约定，再按[系统手册](docs/SYSTEMS.md)追踪具体职业与剧情。

## 开局和操作

按回车或点击开始游戏。在营火旁选狂战士、元素法师或死灵法师，进入灰石村。按住 J 击退六只小鬼，听完莉娅的对话后出村。按 N 学习和拖动技能，按 B 换装。击败獠牙后在村民遗体附近拾取丹的戒指，回村找贝拉交任务。

| 键位 | 操作 |
|---|---|
| WASD / 方向键 | 移动 |
| J | 使用攻击槽，可按住 |
| K / L / U / I / O | 技能槽 1 至 5 |
| 空格 | 喝药 |
| F | 优先拾取，其次对话 |
| M | 打开或关闭大地图 |
| B / N | 背包与技能树 |
| Esc | 暂停、继续或关闭常用面板 |

鼠标可操作摇杆、技能按键、拖动瞄准和换槽。在设置的操作页可编辑按键位置。望门堡及屋顶区域的记录员温德提供本机排名。游戏仅使用本地档案，保留离线版的广告和联网功能边界。

存档目录为 `%APPDATA%\GodotActionRPGKit-Campaign`。支持四个角色位，角色档、共享仓库、图鉴和设置都在此目录。退出或备份前建议用 Esc 返回角色选择。旧工程目录不会被自动导入或覆盖。

[场景与会话接口迁移表](docs/STRUCTURE.md#场景会话和表现的接入方式) · [同屏优化与实测](docs/CAPABILITY.md#同屏优化)

## 工程验证

在项目目录用 PowerShell 运行。图形测试的临时输出目录见命令首行 Test output。[实机画面](docs/campaign/) 包含选角、战斗、背包、技能树、城镇设施、设置和终章。

| 命令 | 内容 |
|---|---|
| `.\Play.cmd --check` | 无窗口启动检查 |
| `.\tests\core.ps1` | 在无游戏脚本、资源和自动加载服务的临时工程中执行 90 项框架断言 |
| `.\tests\run.ps1 -All` | 依赖检查、框架独立用例、主流程、固定种子装备与战斗数值对照、99 区域加载、双世界隔离、空间查询和三职业批量施放 |
| `.\tests\campaign.ps1 -Scopes` | 加载全部游戏脚本，在两个 World 内检查角色、环境、面板、音效、掉落和战斗隔离 |
| `.\tests\campaign.ps1 -Casts` | 单跑 135 组装备配置下的 5,400 次施放与 1,755 次被动等级检查 |
| `.\tests\run.ps1 -Render` | 图形流程及截图 |

测试使用当前工程的数值快照与回归数据，依赖 Windows、PowerShell、Godot 4.8 和 Python 3。持有本地原始素材备份时，可运行 `python tools/assets/check_theme.py assets_original_backup/assets assets` 检查替换资源的尺寸、覆盖和地图配置。该检查另需 Pillow。

## Web 版

安装 Godot 4.8 标准版及对应的 Web 导出模板。在项目目录运行 `./tools/build_web.ps1 -Godot <Godot可执行文件>`。脚本从当前 Git 提交提取游戏运行文件并导出到 `exports/web/`。再次构建可用 `-OutputDirectory` 指定另一个空目录。

网页包使用单线程导出，发布时将输出目录中的 `index.*` 和 `.nojekyll` 作为静态站点托管。GitHub Pages 使用 `gh-pages` 分支根目录。浏览器存档存在访问该站点的浏览器内。[在线版](https://ye1maozi.github.io/GotdotAction/)
