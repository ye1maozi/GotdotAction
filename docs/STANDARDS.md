# 开发与验证规范

## 新增功能放在哪里

- `framework/` 只放主游戏实际使用的通用模块。通过函数参数、Callable 和继承接入，禁止加载具体游戏、数据、图片和测试场景。新模块要有清晰的游戏调用方和可验证的行为。
- `game/` 保存职业、装备规则、怪物行为、任务、场景编排与 UI。涉及剧情、技能 ID、奖励或具体角色的判断放在这里。实际调用关系见 [STRUCTURE.md](STRUCTURE.md)。
- `data/` 放独立数据表。装备表按底材、词缀、稀有名称、暗金、套装、宝石、符文、符文之语和掉落拆分。深渊数值使用 `abyss.txt`。其余职业、任务、区域和怪物定义仍在游戏脚本中。
- 素材集中放入 `assets/`。遵循[资源路径、命名和导入规范](../assets/README.md)。不要改动作为对照的旧工程或引用工程之外的绝对路径。

## 框架接入约定

- 先从现有游戏调用方识别公共规则，保留调用入口与存档字段。数值表、角色资格、地图环境、奖励发放和界面刷新交给调用方。模块关系见 [框架调用表](STRUCTURE.md)。
- 继承战斗基类时由角色驱动状态计时，保持受击回调、受击信号与死亡事件的顺序。抽取函数接收调用方的随机数生成器，保持原表迭代顺序。仅在实际抽中后掷属性数值。
- 装备转移传原字典实例，材料以稳定 ID 区分。批量转移后由游戏统一刷新并标记存档变更。保底发放回调须准确返回是否成功。
- 修改框架时在 [core.gd](../tests/core.gd) 补充独立用例，运行 `.\tests\core.ps1`。该脚本只复制框架与测试代码到临时项目，避免依赖当前游戏的全局类、自动加载节点或资源。

## 逻辑与显示的接口约定

1. 框架模块只读入参和自身状态。角色资格、价格、数值表和存档放在 game 的规则脚本。调用界面只处理选择、确认、提示和刷新。规则函数需要明确的返回值或信号，失败时保留原有物品、金币和点数。
2. 战斗类先计算结果，再同步发出反馈信号。监听器只负责表现。将每次战斗行为的独立计数器放在所属角色上。计时效果选择游戏模拟时间或实际时间后，应保持原暂停行为。
3. 状态快照每项包含 key、left，可选 count。HUD 接手新快照后补充 short、color 和 icon。新增状态时同时登记 [状态样式表](../game/ui/hud/status_view.gd)，不要把图标加载放到伤害判定里。
4. StatBlock.display、StatBlock.diff 和 Items.headline 返回稳定属性 ID。界面使用 [StatView](../game/ui/stat_view.gd) 转为本地化文案。属性差值保留未取整结果，面板显示时忽略绝对值小于 0.5 的变化。
5. 确认窗打开后物品可能已移动。提交操作时重新检查所选实例、锁定状态、容量和价格。批量操作应先验证完整选择，再一次结算。
6. [依赖检查](../tests/audit.py) 扫描框架引用、十五份规则与会话脚本的界面依赖、其中十四份脚本对全局状态的直接引用、Combat 的静态变量与共享世界字段、五个面板的常见直接写入以及两个状态提供者。新增已完成拆分的界面与服务时同步扩展检查范围。静态匹配无法识别所有别名或动态调用，关键操作要补 [规则用例](../tests/game_rules.gd)。

### 计时效果

- 在所属角色的 EffectSet 选择稳定槽位。用 replace 覆盖持续时间和强度，零秒移除。用 stack 叠层并保留最高速率、最长时长及已有跳伤相位。速率以每秒为单位，间隔以秒为单位。周期与回调在首次加入时绑定。
- 每个模拟槽位只登记到一个推进序列。玩家按 BEFORE_ECHO、AFTER_ECHO 两组推进，怪物按 ELEMENT_ORDER 推进。末跳可同步触发死亡、清空或替换槽位。死亡扩散参数应在 clear 前复制。
- 墙钟计时使用 EffectSet.Deadlines，由调用方传入毫秒时间。refresh 返回是否首次激活或过期后再次激活。暂停不冻结这类状态。若要求暂停冻结，使用物理步进。
- 吸血属于瞬时结算，继续使用 Damage.leech 与 TriggerGate。持续伤害可用 TimedStacks。carry_over 决定延迟一跳后保留时间余量还是重启间隔。

### 技能执行与中断

创建技能实例并由所属角色持有执行器。物理帧调用 tick_cooldowns、dispatch 与 update。输入使用 request 提交技能 ID、瞄准和缓冲秒数。游戏层检查乘骑限制，交给 start 检查 can_use 和 reuse_blocked。扣费、冷却和动作初始化只在技能 begin 中执行一次。命中时使用独立的 HitContext，禁止通过 Combat 静态字段切换伤害来源、元素或穿透。中断用 cancel，需要丢弃后续输入时另调 clear_requests。技能 update 可能触发自身死亡或被替换，回调结束后重新读取 current。

### 任务事件和会话

- [QuestJournal](../framework/quests/quest_journal.gd) 发出 changed(kind, key, value)。state 给出新状态，item 给出累计数量，flag 与 boss 给出 true，collect 给出新收集的标识。数量增加可重复，唯一收集应使用 collect。不要直接修改返回的任务字典。
- 使用现有状态、物品和标志时优先走 session.quests 的写入口。新增目标类型还需注册条件提供者，并为实际触发点补事件。World 在同一批事件后统一检查链式完成。需要立刻读取剧情结果时才同步调用 _quest_update。
- 交付前复核 active 和全部目标。用 complete 包裹奖励函数，返回 true 后写入 done。返回 false 时应尚未修改奖励，框架不提供任意副作用回滚。回调中不要递归发放同一任务。
- 从组装入口注入 CharacterSession。服务只操作传入的 hero、inventory()、stock、journal，以 mark_dirty 或 save 通知持久化。测试时传独立字典和回调，验证同 ID 角色隔离与关闭后回调失效。
- 角色属性用 `StatBlock.compute_for(session, equipped, level)`，技能等级用 `session.skill_rank(id, bonus)`。进入新区域时更新 session.region。跨图会失效的延迟事件用 `world.after_delay(seconds, callback, level)`，需要跨图保留时省略 level。回调引用临时目标时先通过实例 ID 查找并验证。
- 新任务交互物统一从 [quest_objects.gd](../game/quests/quest_objects.gd) 的 _place_object 创建，确保进入当前关卡的列表。任务变化后由 World 刷新追踪文字和 NPC 标记。

### 场景服务

- [接口迁移表](STRUCTURE.md#场景会话和表现的接入方式) 列出旧接口及替代方式。新增面板只读所属会话，选择角色之前通过注入的 CampaignStore 查询档案。界面在入树后取依赖，避免在构造函数中查找祖先。
- 生成装备使用 `Items.make(base_id, quality, ilvl, rng, extra, session)`。恢复和刷新传入对应职业，例如 `Items.refresh(item, equipped, session.class_id())`。缺省职业用于离线预览，不能据此推断玩家职业。
- 游戏参数通过 `session.options` 或 `combat.options` 取值，按键位置从 `SceneFeedback.of(self).controls` 读取。离线奖励接口用 `session.offers`，回调与当前角色绑定。
- 只有 Main 组装默认存档、菜单反馈和混音器。游戏逻辑通过会话读写，通过所属场景的反馈节点播放音效。切图时解除环境注册要验证实例仍相等。更新场景服务后运行 `.\tests\campaign.ps1 -Scopes` 和 `python tests/audit.py`。

### 传递一次攻击

伤害入口为 receive_hit。context 仅描述当前一击，伤害数值、暴击、来源坐标单独传入。目标照常执行 take_damage，包括特殊首领的重写。同步回调可读 incoming_hit，异步任务应在发起时保存来源。攻击者可能在飞行期间离场，使用前检查 is_instance_valid。

```gdscript
var context := Actor.Hit.new("sk:" + id, player, "fire", "fire", false)
var dealt := target.receive_hit(context, amount, crit, player.global_position)
```

追加伤害用新上下文。仅归因的物理伤害也可调用 `player.combat.hit_as(...)`。元素倍率取 element，飘字和死亡表现取 appearance。穿透由当前攻击明确指定。火焰解冻、吸血、命中回能和击杀奖励由技能的相应入口决定，直接调用 receive_hit 只执行受击流程。

### 增加一项命中触发效果

在 [PlayerTriggers](../game/actors/player/player_triggers.gd) 注册规则。以飞斧为例，gear 取装备效果等级，目标必须有效，每个渲染帧和物理帧组合最多累计一次，第六次触发。

```gdscript
rules.register(&"melee", "guide_axe", gear, _axe,
    func(target): return is_instance_valid(target), 1, Player.AXE_EVERY)
```

- register 参数依次为事件、效果 ID、等级查询、执行函数、可选资格判断、每帧上限、累计触发间隔和按等级计算间隔的可选函数。等级小于等于零时直接跳过。被动技能可传 hero.passive。
- 执行函数接收目标或技能、数值、当前等级。返回 false 保留就绪状态，例如找不到目标的冰刺。无返回值或返回 true 均视为已执行。同一条规则执行期间禁止自身递归。
- 技能专属规则写在 Skill.register_effects(rules)，同一个类生成多个技能实例时，事件名应按技能 ID 区分，见[诅咒](../game/actors/player/skills/necro/curse.gd)。需要技能自己决定形状或弹道时，执行函数传空 Callable()，按 `trigger(event) > 0` 判断是否满足条件，见[火球](../game/actors/player/skills/mage/fireball.gd)。
- dispatch 按注册顺序同步执行，返回成功触发的条数，包括满足条件的空执行函数。使用每帧上限时必须传入有效帧组合。装备条件每次重新查询，卸装后跳过，已有累计进度随当前角色保留。
- 使用事件注册测试验证条件、顺序、卸装、重入及失败重试。显示层通过信号接收纯表现事件，避免界面监听器改变命中结果。

### 范围查询与增援

技能使用 player.combat.in_circle、in_cone 或 nearest。普通节点在入树后用 Combat.of(self) 取最近的上下文，战斗实体用该上下文的 add_air 或 add_ground 挂载。hit_as、hurt_friend、awake、corpse_life 使用所属战斗实例。跨节点查找使用 Combat.scoped_nodes(self, tag)。不要将场景对象缓存到静态变量中。

空间网格提供候选，游戏做准确形状检测和 targetable 判断。怪物局部坐标移动会更新分格。修改半径或整体移动怪物的父层后调用 combat.crowd.invalidate()，下一次查询重建索引。新地图使用 Level 保存波次标志。排队时写 fired，落地时写 done。若实际执行前切图，回退 fired，以便保留的地图恢复后重试。

## 常用扩展步骤

| 变更 | 代码和数据 | 验证 |
|---|---|---|
| 新职业 | [ClassDefs](../game/actors/player/class_defs.gd) 增加定义与技能表映射。补资源规则、姿态、初始武器、建角展示、装备限制和职业遗物。 | 建角、选择、读档、普攻、资源消耗与恢复、专属装备和佣兵。当前选角排布和四个档位需要单独考虑。 |
| 主动与被动技能 | 在职业技能脚本更新 LIST、PAGE_IDS、SCRIPTS。主动技能继承 [Skill](../game/actors/player/skills/skill.gd) 并实现动作回调。被动接入属性或命中事件。 | 避免重复扣费与重复命中。测试中断、按住、拖动、替换普攻、升级、洗点和装备额外等级。近战普攻以计时到达 47% 出手。 |
| 装备和特效 | 在 [装备表](../data/items/) 增加底材或特殊装备，复用 [Items](../game/items/items.gd) 的实例生成和归档。暗金的 effect 还要有描述和实际触发逻辑。图鉴生成器会核对三张表的效果 ID 与注册或读取位置。若增加新的读取入口，同步更新 [build.py](tools/build.py) 的匹配规则。 | 检查掉落可达性、穿脱、触发条件、数值单位、职业限制和随机值读档。累计套装档位在临界件数和脱下后分别验算。 |
| 主线与支线 | 在 [QuestDefs](../game/quests/quest_defs.gd) 登记任务、接交人、依赖和目标，在 [Quests](../game/quests/quests.gd) 接入条件提供者，由 [World](../game/world/world.gd) 接入交互与掉落，在 [QuestRewards](../game/quests/quest_rewards.gd) 结算数值和道具。 | 验证前置不足、达成前后对话、收集去重、重复交付、跨区域恢复和已完成角色。 |
| 地图和怪物 | [RegionDefs](../game/world/region_defs.gd) 关联模板、地貌和入口。怪物定义在 [MonsterDefs](../game/actors/monsters/monster_defs.gd)。 | 验证区域 ID 唯一、入口可达、首领出现、回城和读档。可在同一物理帧增大半径的怪物须使拥挤索引失效。 |
| 菜单与操作 | [UiScreen](../game/ui/screens/ui_screen.gd) 和 [UiKit](../game/ui/ui_kit.gd) 提供界面基础。地图内弹窗经 World 打开和关闭，输入检查 [Hud](../game/ui/hud/hud.gd) 和 [InputActions](../game/input/input_actions.gd)。 | 640×360 逻辑画布下检查按钮、文字、滚动、暂停恢复、鼠标模拟触控和键盘路径。 |

## 数据与验收

入档 ID 保持稳定。若更名，需更新 `SaveManager` 或 `Items.from_save` 的兼容逻辑。角色状态与账户共享状态分别归档。测试角色和真实角色使用不同目录，严禁把测试章节解锁写入玩家存档。

1. 运行 `python tests/audit.py` 查框架依赖。运行 `python tests/audit.py --compare` 核对旧项目文件和方法。对原表或场景的有意调整也会显示差异。
2. 运行 `.\tests\run.ps1 -All` 验证框架、流程、区域、空间查询和技能施放。新增装备或技能后更新 [casts.gd](../tests/casts.gd) 的预期数量，并为伤害、效果条件和失效路径补独立断言。改 UI 时加测 `.\tests\run.ps1 -Render`，查看临时目录中的实机截图。
3. 改移动或刷怪时运行 `.\tests\bench.ps1 -Compare -Render`，记录场景、数量、P95 与生成耗时。不要用查询耗时推断整个游戏的帧率。若采样后发生资源释放错误，用 `./tests/campaign.ps1 -FrameTime -Render -VerboseEngine` 检查未释放资源的路径。测试必须正常退出，单看 FLOW_PASS 可能漏掉退出时的错误。
4. 执行 `.\docs\tools\refresh.ps1` 更新快照、图鉴和脚本索引，再用 `node docs/tools/check.cjs` 验证链接和检索。公式、路径和验收说明需要同步人工更新。

### 固定种子回归

[flow.gd](../tests/flow.gd) 的 gear_snapshot 使用种子 92147，记录 71 种底材在 1、35、70 级及魔法、稀有两种品质下的初始词缀、可执行的附魔、重铸和名字种子。再记录 50 轮保底、物等和最终随机数状态。UID 不参与对照。

若 GEAR_SNAPSHOT 变化，先核对引擎版本、表的顺序、筛选条件和随机调用次数。用 `.\tests\run.ps1 -Baseline` 复核原工程。仅重构时保持原摘要。设计性改表时记录差异和依据，单独维护新版预期值，保留旧工程断言，避免用同一个新值覆盖两份基准。

RULES_SNAPSHOT 使用种子 712。逐件加入 43 个套装部件，在 1、35、70 级记录属性和效果，再记录 16 组护甲与怪物攻击数据、2 组元素状态和 5 次同帧吸血。共 152 条记录。更新基准时采用与装备摘要相同的对照步骤。
