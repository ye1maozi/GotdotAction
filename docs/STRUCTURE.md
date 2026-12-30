# 工程和依赖

`project.godot` 加载 GameFeel、Sfx 和 SaveManager，再进入 [main.tscn](../game/main/main.tscn)。[Main](../game/main/main.gd) 管标题和选角，[World](../game/world/world.gd) 管地图实例、事件和界面切换。主工程有 332 份游戏脚本，27 份框架脚本，共 359 份。运行时素材在 `assets/`，数值表在 `data/`。

## 框架调用关系

| 通用实现 | 游戏调用方 | 分工 |
|---|---|---|
| [combat_body](../framework/combat/combat_body.gd) | [Actor](../game/actors/actor.gd) 继承 | 生命、减速、易伤、击退、拉拽、击飞、路径缓存及受伤与死亡顺序。Actor 提供地图、地表效果、受击表现和死亡信号。 |
| [hit_context](../framework/combat/hit_context.gd) | combat_body 的 receive_hit 接收单次命中数据 | 记录来源、攻击者、伤害元素、表现类型和穿透。受击期间可读取 incoming_hit，嵌套调用返回时恢复外层。 |
| [effect_triggers](../framework/combat/effect_triggers.gd) | [PlayerTriggers](../game/actors/player/player_triggers.gd) | 按注册顺序处理等级、资格、同帧上限、累计次数、重入与失败重试。每名玩家独立持有实例。 |
| [damage_rules](../framework/combat/damage_rules.gd) | [Progression](../game/core/progression.gd)、战斗基类、[Player](../game/actors/player/player.gd) 和 [Merc](../game/actors/allies/merc.gd) | 护甲曲线、减伤、易伤与单击上限、吸血。游戏指定数值、判定是否穿透及选用哪类抗性。 |
| [effect_set](../framework/combat/effect_set.gd) | [Monster](../game/actors/monsters/monster.gd)、[Player](../game/actors/player/player.gd) | 以槽位管理计时效果。游戏指定双诅咒的替换条件、状态顺序、重型抗性和死亡清理。Deadlines 使用调用方的单调时钟。 |
| [timed_stacks](../framework/combat/timed_stacks.gd) | EffectSet、[Poison](../game/combat/poison.gd) | 叠层、刷新、周期触发和消耗。燃烧按需创建实例，狂乱只计时。 |
| [trigger_gate](../framework/combat/trigger_gate.gd) | [Player](../game/actors/player/player.gd) | 在指定时间窗口内限次，或每隔若干有效事件触发。吸血、命中回能、旋风回怒和飞斧各持独立实例。 |
| [skill_executor](../framework/combat/skill_executor.gd) | Player | 每个操作者持有一个执行器，管理输入缓冲、按住选择、冷却、当前技能及中断。乘骑、追击、命中来源与具体技能留在游戏。 |
| [timed_skill](../framework/combat/timed_skill.gd) | [Skill](../game/actors/player/skills/skill.gd) 继承 | 施放时钟、冷却、连用限制、瞄准形状。消耗、动作和伤害由职业实现。 |
| [skill_bar](../framework/combat/skill_bar.gd) | [SkillSlots](../game/core/skill_slots.gd) | 自动填槽、清理失效技能、交换。职业合法性通过回调传入。 |
| [key_bindings](../framework/input/key_bindings.gd) | [InputActions](../game/input/input_actions.gd) | 用游戏传入的物理键表注册默认映射。 |
| [joystick](../framework/input/joystick.gd) | [AdventureJoystick](../game/ui/hud/virtual_joystick.gd) 继承 | 死区、跟随和拖动向量。具体贴图保留在游戏层。 |
| [json_file](../framework/persistence/json_file.gd) | [SaveManager](../game/core/save_manager.gd) | 读写字典、刷新文件并返回错误。档位、升级、备份和恢复策略属于游戏。 |
| [affix_pool](../framework/progression/affix_pool.gd) | [Items](../game/items/items.gd) | 按标签和权重抽取词缀，排除已用组并控制各类数量。职业、等级和数值掷骰由游戏回调提供。 |
| [item_stacks](../framework/progression/item_stacks.gd) | [Items](../game/items/items.gd) 及通过 Items.Stacks 调用的[仓库规则](../game/items/stash_actions.gd)、[交易](../game/items/merchant.gd)和[物品操作](../game/items/inventory_actions.gd) | 材料增减、序列化、按 ID 合并和装备按实例转移。游戏传入容量、定义查询和构造函数，负责存档和刷新。 |
| [level_curve](../framework/progression/level_curve.gd) | [Progression](../game/core/progression.gd) | 插值与跨级经验结算。等级上限、技能点、奖励曲线由游戏指定。 |
| [loadout](../framework/progression/loadout.gd) | [装备规则](../game/items/equipment.gd) | 预览、穿戴、卸下按同一套槽位冲突规则执行。容量不足或实例已失效时保持原状态。 |
| [modifiers](../framework/progression/modifiers.gd) | [StatBlock](../game/core/stat_block.gd) | 数值累加、字典合并、最高效果等级和先固定后百分比换算。职业属性与套装强化由游戏计算。 |
| [point_allocation](../framework/progression/point_allocation.gd) | [技能训练](../game/core/skill_training.gd) | 投点资格、等级上限、清空并计算返还点数。职业资格、费用、存档和快捷栏同步由游戏负责。 |
| [pity_counter](../framework/progression/pity_counter.gd) | [Loot](../game/items/loot.gd) | 各类保底独立计数。自然掉落时清零，无候选时跳过，补发失败保留进度。装备品质与候选池由游戏决定。 |
| [set_bonuses](../framework/progression/set_bonuses.gd) | [StatBlock](../game/core/stat_block.gd) | 按原表顺序选出所有已达到的件数档位。强化等级、词条和效果叠加保留在游戏。 |
| [weighted_roll](../framework/progression/weighted_roll.gd) | [Loot](../game/items/loot.gd) | 使用传入的随机数生成器按整数权重选条目、按浮点权重选下标。掉落表、物等偏移、寻宝和难度由游戏解释。 |
| [objective_rules](../framework/quests/objective_rules.gd) | [Quests](../game/quests/quests.gd) | 组合条件、数量判断、收集去重。怪物、材料、剧情标志由游戏查询。 |
| [quest_journal](../framework/quests/quest_journal.gd) | [CharacterSession](../game/core/character_session.gd) | 写入任务状态、计数、标志、唯一收集和首领记录。变化后发出事件，派发奖励期间锁住同一任务。 |
| [quest_progress](../framework/quests/quest_progress.gd) | [Quests](../game/quests/quests.gd) 和 [Leaderboard](../game/core/leaderboard.gd) | 计算连续完成的主线数、支线开放条件、任务列表和交付条件。排名复用主线阶段计算。 |
| [tile_grid](../framework/world/tile_grid.gd) | [MapGrid](../game/world/map_grid.gd) 继承 | 地格、遮挡、A*、可达位置与位移裁剪。区域标记和随机拼图位于游戏。 |
| [crowd_grid](../framework/world/crowd_grid.gd) | [Monster](../game/actors/monsters/monster.gd) | 移动分离、圆形、扇形、最近目标及同伴警戒共用空间网格。跨格更新和恢复原顺序由网格处理，准确范围与目标资格由游戏决定。 |

## World 的分工

每个 World 在进入场景树时把一个 [Combat](../game/combat/combat.gd) 实例绑定到自己。Actor 入树时解析最近的战斗上下文。玩家、地图、友军、尸体、训练木桩、射手名额、怪物组和空间索引随实例分开。退出时只释放自己的引用。原本使用 Combat.player、Combat.map 或 Combat.in_circle 的扩展需要改为 world.combat 或 player.combat。一般场景节点可用 Combat.of(self)，离开场景树后应检查返回值。

下表中的地图和剧情模块通过传入的 World 调用场景操作，外部仍可从原 World 方法进入。

| 入口 | 负责的工作 | 与 World 的交接 |
|---|---|---|
| [level.gd](../game/world/level.gd) 与 [level_encounter.gd](../game/world/level_encounter.gd) | Level 持有地图节点，关卡组件登记目标、调度延迟怪群和增援，记录清场 | World 在切换地图时启停组件，接收进度与清场事件，更新小地图和摆放出口 |
| [quest_completion.gd](../game/quests/quest_completion.gd) | 合并任务更新，复核完成条件，用任务日志防止重复发奖，返回奖励与掉落回执 | World 管理什么时候刷新，接收回执后生成掉落实体、更新 HUD 和播放声音 |
| [map_layout.gd](../game/world/map_layout.gd) | 盐堆覆盖、运河开凿、船舱规划和任务点位选择 | 接收 MapGrid，使用地图种子，返回点位与布局方案 |
| [town_sequence.gd](../game/quests/town_sequence.gd) | 集会走位、台词与结束回调、序列编号 | World 负责计时和对话显示。定时回调先核对序列编号和会话，防止已替换的剧情继续播放 |
| [world_drops.gd](../game/items/world_drops.gd) | 经验、怪物与可破坏物掉落、首领保底、任务钥匙、拾取及图鉴登记 | World 传入会话、角色属性和随机数生成器，负责掉落实体、音效与提示 |
| [region_builder.gd](../game/world/region_builder.gd) | 创建普通区域和独立关卡，安排地形、刷怪和地图机关 | World 选择目标区域、保存关卡和切换场景 |
| [frost_events.gd](../game/world/frost_events.gd) | 洞穴、避风屋、冰封村民、营火事件和严寒进度 | World 传入当前区域与玩家位置，提供提示和交互入口 |
| [tide_events.gd](../game/world/tide_events.gd) | 潮汐、渡海、潮钟、木桩救援、浪潮与搁浅事件 | 已触发的潮汐波次保存在对应 Level |
| [quest_objects.gd](../game/quests/quest_objects.gd) | 任务交互物、守卫、掉落物和解锁条件 | 创建时登记到 Level.quest_objects，接近检查只遍历当前地图的登记列表 |
| [campaign_ending.gd](../game/quests/campaign_ending.gd) | 首领死亡、回响、各幕结局、解冻和制作人员名单 | 通过 World 安排延时、切图、对话和提示 |
| [endgame_rewards.gd](../game/core/endgame_rewards.gd) | 首通、技能点、深渊推进、刷取次数、力量加成和职业记录 | 读取并更新传入的会话，返回结算结果，保存和展示由调用方负责 |

## 角色会话与事件边界

1. [SaveManager.select](../game/core/save_manager.gd) 以角色字典、账号资料、标脏和保存回调创建 CharacterSession。按会话延迟构建库存，即使两份角色的 ID 相同也不会共用缓存。共享仓库仍随 profile 落盘。
2. [World](../game/world/world.gd) 和背包、商店、仓库、技能面板在创建时绑定会话。技能训练、装备、物品操作、商店、仓库和[任务奖励](../game/quests/quest_rewards.gd)接收显式会话参数。内存会话测试见 [game_rules.gd](../tests/game_rules.gd)。
3. [属性汇总](../game/core/stat_block.gd)通过 StatBlock.compute_for(session, equipped, level) 读取职业、当前区域、难度、任务奖励、首领之力和技能。技能通过 session.skill_rank(id, bonus) 查询基础等级与装备加成。
4. 角色任务日志同步发送 changed。World 合并一批变化，延后更新目标。对话、首领剧情和切图可即时刷新。奖励服务修改角色和库存，World 根据结算结果生成场景掉落、更新属性、播放声音并显示奖励。
5. 离开角色时先保存，再关闭旧日志并解绑存储回调。场景退出只断开自己的监听。旧场景的延迟刷新会复核会话身份。

## 逻辑和显示如何分工

| 操作 | 修改状态的位置 | 显示的位置 |
|---|---|---|
| 技能加点、洗点 | [skill_training.gd](../game/core/skill_training.gd) 校验职业、技能、可用点数和当前报价，成功后同步槽位 | [skill_screen.gd](../game/ui/screens/skill_screen.gd) 处理长按、拖动、确认框和提示 |
| 穿戴、卸下 | [equipment.gd](../game/items/equipment.gd) 区分主角与佣兵，给框架传入冲突槽位，成功后刷新套装并标记存档 | [inventory_screen.gd](../game/ui/screens/inventory_screen.gd) 选择戒指槽，显示比较结果与失败原因 |
| 分解、锁定、镶嵌 | [inventory_actions.gd](../game/items/inventory_actions.gd) 按实例复核选择并统一结算 | 背包与[炼金](../game/ui/screens/alchemy_screen.gd)共用分解逻辑 |
| 炼金 | [alchemy.gd](../game/items/alchemy.gd) 报价、复核物品与材料、结算并保存。执行后返回回执 | [炼金台](../game/ui/screens/alchemy_screen.gd) 管选择、预览、确认及结果展示 |
| 仓库、商店 | [stash_actions.gd](../game/items/stash_actions.gd) 整理、扩容、转移。[merchant.gd](../game/items/merchant.gd) 管理货品、购买、出售、回购和自动补药 | [仓库](../game/ui/screens/stash_screen.gd)和[商店](../game/ui/screens/merchant_screen.gd)显示容量、价格和交易结果 |
| 受击、格挡、暴击、击杀 | Player 负责减血、回能、技能中断及效果触发。World 创建玩家时绑定监听器 | [player_feedback.gd](../game/fx/player_feedback.gd) 播放音效、闪光、震动、相机和飘字反馈 |
| 状态与属性 | Player 和 Monster 返回状态快照。StatBlock 分装备、套装、成长和最终数值四步计算 | [status_view.gd](../game/ui/hud/status_view.gd) 为状态添加样式。[stat_view.gd](../game/ui/stat_view.gd) 翻译属性 ID 并筛选可见差值 |
| 怪物显示 | Monster 结算护盾、元素倍率，发出 shield_absorbed、element_scaled 信号 | [monster_overlay.gd](../game/ui/world/monster_overlay.gd) 处理受击提示、头顶血条和元素绘制。[elite_ring.gd](../game/ui/world/elite_ring.gd) 处理光圈 |

以击杀精英后的增伤为例。Player.on_monster_died 触发 nearby_death，[PlayerTriggers](../game/actors/player/player_triggers.gd) 检查精英条件和装备等级，更新剩余时间并发出 elite_power_started。Player.power_mult 读取剩余时间，物理更新推进倒计时。反馈监听器播放特效，HUD 从状态快照取到 abyss 显示图标。断开监听器后仍能正确增伤和到期，见[无界面测试](../tests/game_rules.gd)。

## 场景、会话和表现的接入方式

[Main](../game/main/main.gd) 在标题页把默认音频设备交给菜单。选择角色时由 [CampaignStore](../game/core/save_manager.gd) 建立 [CharacterSession](../game/core/character_session.gd)，再调用 `World.new(session, audio)`。测试可以直接用两个角色字典各建一个会话，省略音频参数时该世界静音。World 入树时绑定战斗实例，离开时断开任务监听并释放本世界引用。角色切换时存档服务关闭旧会话，撤销保存、标脏与角色列表回调。

| 旧代码 | 现在的调用 | 生命周期 |
|---|---|---|
| SaveManager.current、Items.state()、Quests.current()、Loot.roll(...) | `session.hero`、`session.inventory()`、`session.quests.current()`、`session.loot.roll(...)` | 任务、难度、钥匙词缀开关、商店和背包随会话，账号仓库随 profile |
| SaveManager.activate_waypoint(id)、SaveManager.save_current() | `session.activate_waypoint(id)`、`session.save()` | 旧进度接口委托会话，存档服务负责文件升级和落盘 |
| SkillSlots.at(slot)、MercDefs.current() | `SkillSlots.at(session, slot)`、`MercDefs.current(session)` | 世界内面板入树后用 `Combat.session_of(self)`，选角与建角由构造函数接收存档服务 |
| Combat.hit_as、hurt_friend、awake、corpse_life | `player.combat.hit_as(...)` 等实例方法 | Actor 直接使用 combat，技能用 player.combat，其他节点用 `Combat.of(self)`，跨世界目标被排除 |
| Lighting.current、Frost.current、Tide.current | `combat.lighting`、`combat.frost`、`combat.tide` | 环境节点入树时登记，离树时按实例清除。缓存地图重新入树时恢复 |
| Tuning.f、SettingsScreen.value、ButtonLayout.center | `session.options.f(key)`、`session.options.value(key)`、`fx.controls.center(id, size)` | [GameOptions](../game/core/tuning.gd) 持有调参和偏好。主程序切换角色时沿用同一份本机设置。相同 GameOptions 的界面同步按键位置。手工构造的独立会话默认仅在内存中保存偏好与布局 |
| Gg.can_show、Gg.ad_finished | `session.offers.can_show(place)`、`session.offers.ad_finished` | [RewardOffers](../game/core/gg.gd) 由每个会话分别创建，离线版保持关闭 |
| Sfx.play、Music.play、GameFeel.shake | `fx.play(...)`、`fx.music(...)`、`fx.shake(...)` | `fx` 取自 `player.combat.feedback` 或 `SceneFeedback.of(self)`，通过 [GameAudio](../game/core/sfx.gd) 播放 |
| FxLib.place(node, pos) | `FxLib.place(fx, node, pos)` | 需要挂载或调度特效的函数显式接收 [SceneFeedback](../game/core/game_feel.gd)，地面层、空中层、灯光和粒子预算分开管理 |

只有 Main 直接访问 SaveManager、Sfx 和 GameFeel 三个自动加载实例。组查询统一走 `Combat.scoped_nodes(self, tag)` 或所属战斗的成员组。目标离树后定位函数可能返回空值。需要延迟执行的技能先捕获战斗实例和当前地图，执行前确认地图仍有效。

[双世界测试](../tests/scopes.gd) 验证同一场景树内的角色、技能、菜单、任务、掉落规则、环境、音效和伤害隔离。主程序在启动时调用 `SaveManager.options.load_all()` 读取原 settings.cfg。设置页和 HUD 均通过注入的对象保存，角色存档格式仍为 v5。默认游戏共用一个混音器以保持切换场景时的音乐连续。系统音频总线、帧率上限、输入、场景树暂停和引擎时间倍率仍可影响整个进程。该测试没有验证两名玩家分屏操作或同时写同一份存档。

World 负责场景编排，角色动作、部分技能特效和特殊首领绘制仍依赖节点。赌博和部分对话结算仍在面板或世界脚本中。

## 在另一个同类项目里复用

保留 `res://framework/` 的相对结构。静态工具可按路径 `preload`。角色基类还会加载 [tile_grid](../framework/world/tile_grid.gd) 和 [damage_rules](../framework/combat/damage_rules.gd)，loadout 使用 item_stacks，复制单个模块时要一起保留它引用的脚本。运行 [独立用例](../tests/core.gd) 可以看到不加载游戏资源的实际调用。

- **战斗**　角色继承 `combat_body.gd`。在物理更新中调用 `_advance_motion(delta, damp)` 推进状态和击退衰减。需要绕障时覆盖 `_navigation_grid()`。受击先检查死亡和无敌，再应用易伤和单次上限，随后扣血、执行反馈及受击回调、发出 `damaged`，最后检查死亡。致死一击的监听器可能看到负生命值。死亡奖励由游戏层在死亡事件中发放。
- **物品**　材料栈至少提供 `id` 和 `count`，同一容器每个 ID 保留一栈。转移时传入源容器内的实际字典实例。词缀池需要 `id`、`kind`、`group`、`tags_allow` 和整数 `weight`。资格回调只做筛选，数值回调使用传入的随机数生成器。
- **保底与任务**　计数和任务状态字典都由调用方持有。保底按传入类别顺序处理，发放回调返回是否成功。任务阶段只统计从第一项起连续为 `done` 的任务，遇到缺口即停止。任务列表包含当前主线、已接支线和已解锁但尚未接取的支线。具体目标和奖励在游戏层实现。

## 游戏目录

| 目录 | 职责 |
|---|---|
| [game/actors](../game/actors/) | 角色、动作、召唤物、佣兵、怪物 AI 和首领 |
| [game/combat](../game/combat/) 与 [game/fx](../game/fx/) | 攻击查询、飞行物、地面技能、命中特效、飘字 |
| [game/core](../game/core/) | 成长、属性、难度、存档、手感和音频 |
| [game/items](../game/items/) 与 [data/items](../data/items/) | 装备实例、词缀、宝石、符文、套装、暗金、掉落 |
| [game/quests](../game/quests/) | 主线、支线、对话、任务物品与交互物 |
| [game/world](../game/world/) | 七幕、随机与固定地图、刷怪、场景机关、区域事件和结局 |
| [game/input](../game/input/) 与 [game/ui](../game/ui/) | 键位、摇杆、HUD、世界标记、菜单、面板与输入路由 |
| [tests](../tests/) | 独立存档回归、源码检查、性能对照 |

框架脚本由游戏脚本按路径加载或继承。`tests/audit.py` 检查框架向游戏的资源引用和全局类名引用，并从游戏脚本追踪框架文件的使用关系。结果属于静态检查，无法证明每条分支在游戏中都能走到。改造同类项目时应按需选取通用模块。具体战斗仍依赖 Player、Monster 和 Combat。World 仍协调对话、场景掉落、难度和终章模块。
