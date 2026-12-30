# 游戏规则与数据清单

[系统手册](SYSTEMS.md) · [脚本索引](CODE.md) · [离线搜索](index.html)

技能数值为参数原值。hit、life、armor 需要换算。装备按配置区间列出，70 级单件属性取自固定种子的物等样例。件数累计行只列套装额外加成，角色和物等均为 70，各档不能相加。默认查看顺序区域的配置等级，实际等级另受难度影响。

[职业](#职业) · [技能](#技能) · [套装](#套装) · [暗金](#暗金) · [底材](#底材) · [词缀](#词缀) · [符文之语](#符文之语) · [镶嵌材料](#镶嵌材料) · [炼金](#炼金) · [属性字典](#属性字典) · [装备特效](#装备特效) · [掉落表](#掉落表) · [任务](#任务) · [职业遗物](#职业遗物) · [任务物品](#任务物品) · [角色与对话](#角色与对话) · [幕与路线](#幕与路线) · [区域](#区域) · [怪物与首领](#怪物与首领) · [佣兵](#佣兵) · [深渊之力](#深渊之力) · [回响之门](#回响之门) · [系统设置](#系统设置) · [神龛](#神龛) · [怪物词缀](#怪物词缀) · [武器动作](#武器动作) · [赌博](#赌博) · [等级成长](#等级成长) · [深渊曲线](#深渊曲线)

## 职业

|名称 / ID|分类|规则与参数|
|---|---|---|
|[狂战士](../game/actors/player/class_defs.gd)<br>berserker|近战 · 怒气|定位　霜鬃部族最后的幸存者，循着先祖之灵的指引南下。贴身肉搏，越打越凶。<br>初始装备　小圆盾、短剑<br>技能页　战技、战吼、本能<br>资源　怒气 100，每级 +0，每秒自然回复 0%<br>可用武器　sword、axe、mace|
|[元素法师](../game/actors/player/class_defs.gd)<br>mage|远程 · 法力|定位　禁书库的学徒，带着导师留下的杖去找松动的封印。站得远远的，放火、冰、电。<br>初始装备　水晶球、白蜡魔杖<br>技能页　火焰、冰霜、闪电、秘法<br>资源　法力 50，每级 +3，每秒自然回复 9%<br>可用武器　staff、wand、orb|
|[死灵法师](../game/actors/player/class_defs.gd)<br>necro|召唤 · 法力|定位　墓园守夜人的传人，要让不肯躺下的死者重新安息。带一队骷髅替自己打。<br>初始装备　旧骨颅、白蜡魔杖<br>技能页　召唤、白骨、诅咒<br>资源　法力 50，每级 +3，每秒自然回复 10%<br>可用武器　wand、skull|

## 技能

|名称 / ID|分类|规则与参数|
|---|---|---|
|[攻击](../game/actors/player/skills/berserker_skills.gd)<br>attack|狂战士 / 战技 / 基础|说明　向前挥砍，面前扇形里的敌人都会被打到，按住一直砍。基础技能，一直会，不用加点。<br>消耗　没有冷却 · 命中获得怒气|
|[架势重击](../game/actors/player/skills/berserker_skills.gd)<br>bash|狂战士 / 战技 / 主动|说明　点一下：把面前的一个敌人打飞，撞到墙会晕；撞到别的敌人，两个都受伤、都晕，被撞的还会接着往前滑。按住：站定举起架势，正面受到的伤害减少 70%，最多 3 秒；松手打飞面前的敌人，挡下的伤害越多、护甲越高，这一下越重。拖动技能键选方向。精英和 Boss 打不飞。<br>消耗　冷却 3 秒 · 命中获得怒气<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>armor　200   /   200   /   200<br>cap　600   /   600   /   600<br>cd　3   /   3   /   3<br>伤害 · dmg　208.8   /   288   /   376<br>guard　70   /   70   /   70<br>hold　3   /   3   /   3<br>rage　15   /   15   /   15<br>挡下伤害 · store　8.2   /   10   /   12<br>晕眩 · stun　1.05   /   1.5   /   2|
|[狂乱](../game/actors/player/skills/berserker_skills.gd)<br>frenzy|狂战士 / 战技 / 主动|说明　往前一步连砍，按住一直砍。每次砍中叠一层狂乱（最多 5 层），每层加快攻击和移动；3 秒没砍中就掉光。<br>消耗　没有冷却 · 命中获得怒气<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>伤害 · dmg　70.992   /   97.92   /   127.84<br>每层移速 · move　4.3   /   7   /   10<br>rage　6   /   6   /   6<br>每层攻速 · spd　3.15   /   4.5   /   6|
|[链斧](../game/actors/player/skills/berserker_skills.gd)<br>chain_axe|狂战士 / 战技 / 主动|说明　甩出带铁链的斧头，勾住路上第一个敌人：普通敌人被拖到你脚下，晕一下；精英和 Boss 拖不动，就把你自己拽过去。拖动技能键选方向，点一下朝最近的敌人。<br>消耗　命中获得怒气<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>冷却 · cd　4.9   /   4   /   3<br>伤害 · dmg　104.4   /   144   /   188<br>rage　10   /   10   /   10<br>距离 · range　6.1   /   7   /   8<br>stun　0.5   /   0.5   /   0.5|
|[跳斩](../game/actors/player/skills/berserker_skills.gd)<br>leap|狂战士 / 战技 / 主动|说明　跳向落点砸地，落地时伤害周围的敌人，把普通敌人震倒一下。跳在空中时不会受伤。拖动技能键选落点，点一下跳向最近的敌人。<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>冷却 · cd　5.9   /   5   /   4<br>落地伤害 · dmg　104.4   /   144   /   188<br>stun　0.4   /   0.4   /   0.4|
|[处决](../game/actors/player/skills/berserker_skills.gd)<br>execute|狂战士 / 战技 / 主动|说明　砍一刀。对晕眩或残血的敌人伤害翻几倍，对别的敌人只是普通的一刀；砍死目标时冷却立刻好，并获得怒气。会自动挑身边晕眩或残血的敌人。<br>消耗　冷却 2 秒<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>cd　2   /   2   /   2<br>伤害 · dmg　120.06   /   165.6   /   216.2<br>残血 · low　25.25   /   27.5   /   30<br>晕眩或残血时 · mult　3   /   3   /   3<br>rage　15   /   15   /   15|
|[地裂](../game/actors/player/skills/berserker_skills.gd)<br>slam|狂战士 / 战技 / 主动|说明　砸地，把身边一圈的敌人吸到脚下，受伤并减速 2 秒。精英和 Boss 吸不动，但照样受伤。<br>消耗　15 怒气 · 冷却 2 秒<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>cd　2   /   2   /   2<br>cost　15   /   15   /   15<br>伤害 · dmg　208.8   /   288   /   376<br>范围 · radius　3.55   /   4   /   4.5<br>减速 · slow　31   /   40   /   50|
|[旋风斩](../game/actors/player/skills/berserker_skills.gd)<br>whirlwind|狂战士 / 战技 / 主动|说明　按住一直转，用摇杆控制方向，可以穿过敌人。身上的怒气越多转得越疼：没有怒气时每一下 85%，每有 1 点怒气多 0.3%（100 怒气 115%，200 怒气 145%）。转的时候，装备的命中回怒每转一圈（4 下）算一次。<br>消耗　每秒 20 怒气<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>cost　20   /   20   /   20<br>每一下 · dmg　73.08   /   100.8   /   131.6<br>low　85   /   85   /   85<br>每点怒气 · per　0.3   /   0.3   /   0.3|
|[怒斩](../game/actors/player/skills/berserker_skills.gd)<br>fury|狂战士 / 战技 / 主动|说明　花光所有怒气劈出一斧，怒气越多这一刀越重，能劈穿敌人的盾和格挡；劈死敌人时退回一半花掉的怒气。之后 4 秒你的护甲变成 0。拖动技能键选方向，点一下朝最近的敌人。<br>消耗　至少 20 怒气 · 一次花光<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>break　4   /   4   /   4<br>基础 · dmg　208.8   /   288   /   376<br>min　20   /   20   /   20<br>每点怒气 · per　5   /   5   /   5<br>refund　50   /   50   /   50|
|[挑衅](../game/actors/player/skills/berserker_skills.gd)<br>howl|狂战士 / 战吼 / 主动|说明　大吼一声激怒身边的敌人：普通敌人冲过来只打你，出手快一半；这段时间你的护甲提高。精英和 Boss 不会被激怒，但你照样加护甲。<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>护甲 · armor　20.5   /   25   /   30<br>冷却 · cd　15.7   /   13   /   10<br>范围 · radius　4.1   /   5   /   6<br>激怒 · time　4.1   /   5   /   6|
|[战吼](../game/actors/player/skills/berserker_skills.gd)<br>warcry|狂战士 / 战吼 / 主动|说明　立刻获得一大截怒气，身边的敌人破甲：受到的所有伤害提高。<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>冷却 · cd　29.5   /   25   /   20<br>radius　4   /   4   /   4<br>怒气 · rage　25.5   /   30   /   35<br>持续 · time　8.2   /   10   /   12<br>破甲 · vuln　15.3   /   18   /   21|
|[震吼](../game/actors/player/skills/berserker_skills.gd)<br>war_shout|狂战士 / 战吼 / 主动|说明　一声震吼，伤害身边一圈敌人，全部晕眩。<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>冷却 · cd　11.8   /   10   /   8<br>伤害 · dmg　93.96   /   129.6   /   169.2<br>radius　4.05   /   4.5   /   5<br>晕眩 · stun　1.25   /   1.7   /   2.2|
|[搜刮](../game/actors/player/skills/berserker_skills.gd)<br>scavenge|狂战士 / 战吼 / 主动|说明　对着身边刚死的敌人吼一声，每具尸体有几率再掉一次东西。每具尸体只能搜一次，死了几秒以后就搜不了了。<br>消耗　冷却 3 秒<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>cd　3   /   3   /   3<br>几率 · chance　32   /   50   /   70<br>范围 · radius　4.1   /   5   /   6|
|[剑专精](../game/actors/player/skills/berserker_skills.gd)<br>m_sword|狂战士 / 本能 / 被动|说明　拿剑（单手剑、巨剑）时伤害和攻击速度提高；普通攻击和狂乱每砍中 4 刀，第 4 刀连砍两下。<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>伤害 · dmg　15.66   /   21.6   /   28.2<br>every　4   /   4   /   4<br>攻击速度 · spd　5.5   /   10   /   15|
|[斧专精](../game/actors/player/skills/berserker_skills.gd)<br>m_axe|狂战士 / 本能 / 被动|说明　拿斧（单手斧、巨斧）时伤害和暴击率提高；暴击会让敌人破甲 4 秒（受到的所有伤害提高）。<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>暴击率 · crit　3.3   /   6   /   9<br>伤害 · dmg　15.66   /   21.6   /   28.2<br>time　4   /   4   /   4<br>暴击破甲 · vuln　10.5   /   15   /   20|
|[锤专精](../game/actors/player/skills/berserker_skills.gd)<br>m_mace|狂战士 / 本能 / 被动|说明　拿锤（单手锤、巨锤）时伤害提高，普通攻击打退得更远；被普通攻击打退的敌人撞到墙会晕，撞到别的敌人两个都晕。<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>伤害 · dmg　15.66   /   21.6   /   28.2<br>knock　20   /   20   /   20<br>撞墙晕眩 · stun　0.63   /   0.9   /   1.2|
|[痛怒](../game/actors/player/skills/berserker_skills.gd)<br>pain_rage|狂战士 / 本能 / 被动|说明　挨打时获得怒气，伤得越重获得越多。<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>每掉 1% 生命 · mult　1.1   /   2   /   3|
|[血怒](../game/actors/player/skills/berserker_skills.gd)<br>blood_rage|狂战士 / 本能 / 被动|说明　生命越低，伤害和生命偷取越高；生命见底时最高。<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>伤害 · dmg　31.32   /   43.2   /   56.4<br>生命偷取 · leech　3.3   /   6   /   9|
|[不倒](../game/actors/player/skills/berserker_skills.gd)<br>unbroken|狂战士 / 本能 / 被动|说明　受到致命伤时留下 1 点生命，接下来一小会儿不会受伤。之后要过很久才能再触发（左上角显示还要多久）。<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>冷却 · cd　117   /   90   /   60<br>不会受伤 · inv　2.05   /   2.5   /   3|
|[铁骨](../game/actors/player/skills/berserker_skills.gd)<br>iron_bone|狂战士 / 本能 / 被动|说明　生命上限和护甲提高。被敌人近身打中时，反弹伤害给它：护甲挡掉的越多，反弹越疼。<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>护甲 · armor　18   /   45   /   75<br>生命上限 · life　9.5   /   23   /   38<br>反弹 · thorns　110   /   200   /   300|
|[魔弹](../game/actors/player/skills/mage_skills.gd)<br>magic_bolt|元素法师 / 火焰 / 基础|说明　射出一发会拐弯的魔弹，自己追最近的敌人，按住一直射。基础技能，一直会，不用加点。<br>消耗　不花法力 · 打中回一点法力<br>标签　投射、连发<br>等级样本　基础攻击固定 Lv.1<br>dmg　70<br>mana　4.4|
|[火球](../game/actors/player/skills/mage_skills.gd)<br>fireball|元素法师 / 火焰 / 主动|说明　射出一颗火球，打中敌人炸开一小圈，炸到的敌人都点燃一层；已经在烧的点燃两层。拖动技能键选方向，点一下朝最近的敌人。<br>消耗　法力很高<br>标签　投射、范围<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>法力 · cost　43.65   /   49.5   /   56<br>暴击率 · crit　12   /   30   /   40<br>伤害 · dmg　307.4841   /   424.116   /   553.707<br>爆炸范围 · radius　1.62   /   1.8   /   2|
|[烈焰喷射](../game/actors/player/skills/mage_skills.gd)<br>flame_jet|元素法师 / 火焰 / 主动|说明　按住朝前喷火，烧到的敌人一直掉血，有几率点燃。越喷越旺：一直按着，2 秒内伤害涨到刚开始的 2 倍，松手就回去。喷不远，要贴近；可以边喷边走，朝目标喷。<br>消耗　按住一直花很多法力<br>标签　持续、近距<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>点燃几率 · burn　26   /   35   /   45<br>每秒法力 · cost　68   /   77   /   87<br>暴击率 · crit　12   /   30   /   40<br>每秒伤害 · dmg　447.2496   /   616.896   /   805.392<br>距离 · range　3.03   /   3.3   /   3.6|
|[流星](../game/actors/player/skills/mage_skills.gd)<br>meteor|元素法师 / 火焰 / 主动|说明　召下一颗流星，1.2 秒后才砸到落点，砸中的敌人受到很高的伤害、点燃，普通敌人被砸倒一会儿；地上留一片火，站在上面的敌人一直掉血，每秒多点燃一层。落点周围 3 格里还会一颗接一颗随机砸下 5 颗，每颗都一样。拖动技能键选落点，点一下砸最近的敌人。<br>消耗　法力极高<br>标签　范围、冷却<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>冷却 · cd　6.9   /   6   /   5.5<br>cost　73.08   /   82.8   /   93.6<br>暴击率 · crit　12   /   30   /   40<br>伤害 · dmg　301.89348   /   416.4048   /   543.6396<br>地上的火 · fire　97.83585   /   134.946   /   176.1795<br>范围 · radius　1.83   /   2.1   /   2.4<br>time　3.1   /   4   /   5|
|[燃尽](../game/actors/player/skills/mage_skills.gd)<br>combust|元素法师 / 火焰 / 主动|说明　把身边所有敌人身上的燃烧一次引爆：每层燃烧炸一下（能暴击），还没烧完的燃烧一次烧完，炸到旁边的敌人。被炸死的敌人再炸一圈，把旁边的点燃引爆，一个接一个（一次最多连 8 下）。每引爆一层回一点法力。引爆以后燃烧就没了。<br>消耗　法力中等<br>标签　范围、冷却<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>cd　3   /   3   /   3<br>cost　34.5   /   39   /   44<br>暴击率 · crit　12   /   30   /   40<br>每层 · dmg　61.49682   /   84.8232   /   110.7414<br>范围 · radius　4.05   /   4.5   /   5<br>溅到旁边 · splash　51   /   60   /   70|
|[冰霜新星](../game/actors/player/skills/mage_skills.gd)<br>frost_nova|元素法师 / 冰霜 / 主动|说明　身边炸开一圈寒气，伤害低，有几率把敌人冻住；没冻住的变冰冷，走得慢。精英和 Boss 冻住的几率和时间都小得多。<br>消耗　法力中等<br>标签　范围、冷却<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>冷却 · cd　5.9   /   5   /   4<br>冻住几率 · chance　31.5   /   45   /   60<br>cost　27.4   /   31   /   35<br>伤害 · dmg　83.52   /   115.2   /   150.4<br>冻住 · freeze　2.325   /   3   /   3.75<br>范围 · radius　3.04   /   3.4   /   3.8|
|[冰晶塔](../game/actors/player/skills/mage_skills.gd)<br>ice_turret|元素法师 / 冰霜 / 主动|说明　在落点立一座冰晶，自己朝附近的敌人射冰片，每片都有几率冻住。最多同时立 2 座，再立就把最早那座换掉；你走远了它会化掉。拖动技能键选落点。<br>消耗　法力中等<br>标签　召唤、持续<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>冻住几率 · chance　12.6   /   18   /   24<br>cost　33.5   /   38   /   43<br>冰片伤害 · dmg　24.012   /   33.12   /   43.24<br>freeze　1.545   /   1.95   /   2.4<br>range　5   /   5   /   5<br>射得多快 · rate　0.69   /   0.6   /   0.5<br>持续 · time　8.25   /   10.5   /   13|
|[冰牢](../game/actors/player/skills/mage_skills.gd)<br>ice_prison|元素法师 / 冰霜 / 主动|说明　在落点升起一圈冰柱，把里面的敌人关住几秒，关住的不能走也不能出手。这不是冻住，火打进去也不会放出来。精英和 Boss 关得短。拖动技能键选落点。<br>消耗　法力中等<br>标签　地面、冷却<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>冷却 · cd　9.8   /   8   /   6<br>cost　38.57   /   43.7   /   49.4<br>范围 · radius　1.83   /   2.1   /   2.4<br>关住 · time　3.64   /   4.9   /   6.3|
|[冰锥](../game/actors/player/skills/mage_skills.gd)<br>ice_lance|元素法师 / 冰霜 / 主动|说明　射出一根冰锥，穿过一整排敌人。伤害很低，但打中冻住的敌人是好几倍，而且不会让它解冻；打中冰冷的敌人也多一些。拖动技能键选方向，点一下朝最近的敌人。<br>消耗　法力低<br>标签　投射<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>对冰冷的 · chill　1.52   /   1.7   /   1.9<br>cost　14.21   /   16.1   /   18.2<br>伤害 · dmg　64.728   /   89.28   /   116.56<br>对冻住的 · mult　3.1   /   4   /   5|
|[连锁闪电](../game/actors/player/skills/mage_skills.gd)<br>chain_lightning|元素法师 / 闪电 / 主动|说明　一道闪电打最近的敌人，再一个接一个跳到附近的敌人身上，打到的都会感电。感电的敌人挨打时，电会跳到旁边一个敌人身上。按住一直放；和普通攻击一样，攻击速度、施法速度都让它放得更快（加起来最多 +75%）。<br>消耗　法力很低<br>标签　投射、连发<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>cost　15.22   /   17.2   /   19.4<br>伤害 · dmg　73.08   /   100.8   /   131.6<br>跳多远 · jump　5.07   /   5.7   /   6.4<br>打几个 · jumps　3.55   /   4   /   4.5<br>range　8   /   8   /   8<br>shock　4   /   4   /   4|
|[静电力场](../game/actors/player/skills/mage_skills.gd)<br>static_field|元素法师 / 闪电 / 主动|说明　很大一圈电场，按敌人现在的生命削掉一截：血越多削得越多，削不死人。对 Boss 只有一半。<br>消耗　法力很低<br>标签　范围、冷却<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>cd　4   /   4   /   4<br>cost　20.3   /   23   /   26<br>削掉 · pct　21   /   30   /   40<br>范围 · radius　6.55   /   7   /   7.5|
|[雷暴](../game/actors/player/skills/mage_skills.gd)<br>thunderstorm|元素法师 / 闪电 / 主动|说明　头顶招来一团雷云跟着你走，一段时间里自己朝身边很大一圈里的敌人劈雷，劈到的会感电。再放一次是重新计时。<br>消耗　法力低<br>标签　持续、自动<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>cd　1   /   1   /   1<br>cost　44.66   /   50.6   /   57.2<br>每道雷 · dmg　57.42   /   79.2   /   103.4<br>多久一道 · interval　0.98   /   0.8   /   0.6<br>range　8   /   8   /   8<br>shock　4   /   4   /   4<br>持续 · time　21   /   30   /   40|
|[传送](../game/actors/player/skills/mage_skills.gd)<br>teleport|元素法师 / 闪电 / 主动|说明　瞬移到落点，能越过敌人，不能穿墙。打死感电的敌人时，冷却立刻好。拖动技能键选落点，点一下朝摇杆方向或面前。<br>消耗　冷却 3 秒<br>标签　位移、冷却<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>cd　3   /   3   /   3<br>cost　18.27   /   20.7   /   23.4<br>距离 · range　6.1   /   7   /   8|
|[法力护盾](../game/actors/player/skills/mage_skills.gd)<br>mana_shield|元素法师 / 秘法 / 主动|说明　一段时间里，受到的伤害有一部分先扣法力。法力扣光了就全扣生命。<br>消耗　法力中等<br>标签　防御<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>先扣法力 · absorb　42   /   60   /   70<br>cd　1   /   1   /   1<br>cost　44.66   /   50.6   /   57.2<br>每点法力挡 · per　2.1   /   3   /   4<br>持续 · time　31   /   40   /   50|
|[温暖](../game/actors/player/skills/mage_skills.gd)<br>warmth|元素法师 / 秘法 / 被动|说明　法力回复加快。<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>法力回复 · regen　35   /   125   /   225|
|[元素共鸣](../game/actors/player/skills/mage_skills.gd)<br>resonance|元素法师 / 秘法 / 被动|说明　敌人身上的元素状态越多（燃烧、冰冷或冻住、感电），你的法术打它越疼。<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>每种状态 · dmg　8.35   /   11.5   /   15|
|[元素交替](../game/actors/player/skills/mage_skills.gd)<br>alternation|元素法师 / 秘法 / 被动|说明　换一系施法（火、冰、电之间换）时，这一发的伤害提高。<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>这一发 · dmg　20.88   /   28.8   /   37.6|
|[骷髅战士](../game/actors/player/skills/necro_skills.gd)<br>raise_skeleton|死灵法师 / 召唤 / 主动|说明　在身边召出近战骷髅，按一下召到满为止（多召一只多花一份法力，法力不够就停），一直跟着你，被打死才没。已经满了再放，最早召的那只散掉、换一只满血的。不要尸体。<br>消耗　法力中等 · 不要尸体<br>标签　召唤<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>cost　35.53   /   40.3   /   45.6<br>最多 · count　7.1   /   8   /   9<br>每一下 · dmg　100   /   137.98   /   180.18<br>生命 · life　82.5   /   150   /   225|
|[骷髅弓手](../game/actors/player/skills/necro_skills.gd)<br>raise_archer|死灵法师 / 召唤 / 主动|说明　在身边召出远程骷髅，按一下召到满为止（多召一只多花一份法力，法力不够就停），站在后面射箭，血薄。数量和骷髅战士分开算。不要尸体。<br>技能 · 散射箭：每 10 秒一次，连射 3 轮，每轮 3 支箭扇形射出，每支和普通一箭一样疼。<br>消耗　法力中等 · 不要尸体<br>标签　召唤<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>cost　35.53   /   40.3   /   45.6<br>最多 · count　1.15   /   2   /   2<br>每一箭 · dmg　206.696   /   285.05   /   372.11<br>生命 · life　47.5   /   81.25   /   118.75|
|[骨魔像](../game/actors/player/skills/necro_skills.gd)<br>bone_golem|死灵法师 / 召唤 / 主动|说明　用白骨拼出一个大块头，只能有一个，再放是重召一个满血的。血很厚、走得慢、打得慢，每隔几秒捶一下地，让身边的普通怪只打它。被打碎以后要等一段时间才能再召。不要尸体。<br>技能 · 雷霆一击：每 10 秒一次，天上一道雷劈下来，身边 2.5 格的敌人受到普通一下 2.5 倍的伤害。<br>消耗　法力高 · 打碎后要冷却<br>标签　召唤<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>打碎后冷却 · cd　9.8   /   8   /   6<br>cost　74.09   /   83.9   /   94.8<br>每一下 · dmg　250.382   /   345.35   /   450.87<br>生命 · life　337.5   /   562.5   /   812.5|
|[献祭](../game/actors/player/skills/necro_skills.gd)<br>sacrifice|死灵法师 / 召唤 / 主动|说明　离落点最近的一只自己的骷髅（不含骨魔像）当场炸开，伤到身边一圈的敌人，伤害按这只骷髅的最大生命算。炸完原地留下一堆白骨，算一具尸体。拖动技能键选落点，点一下选离你最近的骷髅。<br>消耗　法力低<br>标签　范围、召唤<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>cd　0.8   /   0.8   /   0.8<br>cost　14.72   /   16.7   /   18.9<br>伤害 · dmg　66.816   /   92.16   /   120.32<br>范围 · radius　2.03   /   2.3   /   2.6|
|[亡灵精通](../game/actors/player/skills/necro_skills.gd)<br>minion_mastery|死灵法师 / 召唤 / 被动|说明　所有召唤物（骷髅、骨魔像、尸变站起来的骷髅）的生命和伤害提高。<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>伤害 · dmg　15.66   /   21.6   /   28.2<br>生命 · life　24   /   60   /   100|
|[骨牙](../game/actors/player/skills/necro_skills.gd)<br>bone_teeth|死灵法师 / 白骨 / 基础|说明　朝面前喷一把骨牙，几颗一起呈扇形飞出去，射得不远；每颗单独算伤害，贴脸几颗全中，离远了只中一两颗。按住一直喷。基础技能，一直会，不用加点。<br>消耗　不花法力<br>标签　投射、连发<br>等级样本　基础攻击固定 Lv.1<br>count　4<br>dmg　27|
|[骨矛](../game/actors/player/skills/necro_skills.gd)<br>bone_spear|死灵法师 / 白骨 / 主动|说明　射出一根骨矛，飞得快、射得远，穿过一整条线上所有的敌人。白骨能劈穿敌人的举盾格挡和血盾。拖动技能键选方向，点一下朝最近的敌人。<br>消耗　法力中等<br>标签　投射<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>法力 · cost　26.39   /   29.9   /   33.8<br>伤害 · dmg　208.8   /   288   /   376|
|[骨灵](../game/actors/player/skills/necro_skills.gd)<br>bone_spirit|死灵法师 / 白骨 / 主动|说明　放出一团骨灵，飞得很慢，自己去追最近的敌人，目标死了就换下一个；打中炸开一小圈，单下伤害最高。慢，要提前放。<br>消耗　法力高<br>标签　投射<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>法力 · cost　40.6   /   46   /   52<br>伤害 · dmg　313.2   /   432   /   564<br>炸开 · radius　1.32   /   1.5   /   1.7|
|[尸爆](../game/actors/player/skills/necro_skills.gd)<br>corpse_explosion|死灵法师 / 白骨 / 主动|说明　引爆一具尸体，炸一圈。伤害按那只怪的最大生命算，精英的尸体炸得更疼（最多按普通怪的 2 倍算）；和你自己的法术伤害无关，只吃范围和诅咒。拖动技能键选落点，点一下炸离你最近的尸体。<br>消耗　一具尸体 · 法力中等<br>标签　范围、尸体<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>cost　20.3   /   23   /   26<br>伤害 · pct　49.07   /   67.7   /   80<br>范围 · radius　2.24   /   2.6   /   3|
|[收魂](../game/actors/player/skills/necro_skills.gd)<br>soul_harvest|死灵法师 / 白骨 / 被动|说明　身边有敌人死的时候回法力，不管是谁杀的（你、骷髅、尸爆都算）。<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>每死一个 · mana　6.7   /   14.8   /   23.8|
|[伤害加深](../game/actors/player/skills/necro_skills.gd)<br>amplify|死灵法师 / 诅咒 / 主动|说明　落点一圈的敌人挂上诅咒：受到的所有伤害提高，你、召唤物、雇佣兵打它都算。一个敌人同时只挂一个诅咒，后挂的顶掉前面的。<br>消耗　法力低<br>标签　诅咒<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>受到伤害 · amp　15.6   /   21   /   27<br>cost　17.76   /   20.1   /   22.7<br>radius　2.55   /   3   /   3.5<br>持续 · time　8.4   /   12   /   16|
|[衰老](../game/actors/player/skills/necro_skills.gd)<br>decrepify|死灵法师 / 诅咒 / 主动|说明　落点一圈的敌人挂上诅咒：走得慢、出手慢，打人疼得少。一个敌人同时只挂一个诅咒。<br>消耗　法力低<br>标签　诅咒<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>cost　23.85   /   27   /   30.5<br>radius　2.55   /   3   /   3.5<br>变慢 · slow　36   /   45   /   55<br>持续 · time　6.3   /   9   /   12|
|[饥渴](../game/actors/player/skills/necro_skills.gd)<br>thirst|死灵法师 / 诅咒 / 主动|说明　落点一圈的敌人挂上诅咒：谁打中它，谁就按打出的伤害回一点生命，你、召唤物、雇佣兵都算。一个敌人同时只挂一个诅咒。<br>消耗　法力低<br>标签　诅咒<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>cost　17.76   /   20.1   /   22.7<br>回血 · leech　8.6   /   14   /   20<br>radius　2.55   /   3   /   3.5<br>持续 · time　8.4   /   12   /   16|
|[尸变](../game/actors/player/skills/necro_skills.gd)<br>reanimate|死灵法师 / 诅咒 / 主动|说明　落点一圈的敌人挂上诅咒：挂着诅咒死掉的，过一会儿自己站起来，变成你的骷髅，打一会儿就散，散了不留尸体。站起来的骷髅不花尸体、不占骷髅战士的名额，同时最多 2 只。一个敌人同时只挂一个诅咒。<br>消耗　法力低<br>标签　诅咒<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>cost　23.85   /   27   /   30.5<br>每一下 · dmg　136.235   /   187.85   /   245.2<br>站多久 · last　10.5   /   15   /   20<br>生命 · life　82.5   /   150   /   225<br>radius　2.55   /   3   /   3.5<br>time　8.4   /   12   /   16|
|[恐慌](../game/actors/player/skills/necro_skills.gd)<br>terror|死灵法师 / 诅咒 / 主动|说明　落点一圈的普通敌人挂上诅咒：掉头逃跑，逃跑时不出手。精英和 Boss 不怕，挂上了也只是占着诅咒的位子。一个敌人同时只挂一个诅咒。<br>消耗　法力低<br>标签　诅咒、冷却<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>冷却 · cd　11.8   /   10   /   8<br>cost　23.85   /   27   /   30.5<br>范围 · radius　2.55   /   3   /   3.5<br>逃跑 · time　3.1   /   4   /   5|
|[诅咒延伸](../game/actors/player/skills/necro_skills.gd)<br>curse_reach|死灵法师 / 诅咒 / 被动|说明　诅咒落点那一圈更大，挂的时间更长。<br>等级样本　Lv.1   /   Lv.10   /   Lv.20（原始参数）<br>范围 · area　18   /   45   /   75<br>持续 · time　18   /   45   /   75|

## 套装

|名称 / ID|分类|规则与参数|
|---|---|---|
|[风暴之主](../data/items/sets.json)<br>set_storm|4 件 / 常规池|风暴之冠　头盔 · 角盔 · 需求基准 18 · s_storm_crown<br>旋风斩等级 1 · 生命 11 life · 闪电抗性 15 %<br>风暴之铠　衣服 · 板甲 · 需求基准 18 · s_storm_mail<br>护甲 15 armor · 生命 15 life · 闪电抗性 20 %<br>风暴之戒　戒指 · 戒指 · 需求基准 18 · s_storm_grip<br>攻击速度 10 % · 闪电伤害 6 hit<br>风暴之束　腰带 · 铁腰带 · 需求基准 18 · s_storm_cord<br>怒气上限 15 · 闪电抗性 15 %<br>2 件　+闪电伤害（约参照一刀的 5%，随等级涨）<br>3 件　技能的怒气消耗 -25%；弱版特效：旋风斩期间，每 1 秒向附近最多 2 个敌人释放连锁闪电<br>whirlwind_chain_lightning · 效果等级 1<br>4 件　完整版特效：旋风斩期间，每 0.5 秒向附近最多 3 个敌人释放连锁闪电<br>whirlwind_chain_lightning · 效果等级 2<br>风暴之冠 · 70级　旋风斩等级 1 · 生命 106 · 闪电抗性 23 %<br>风暴之铠 · 70级　护甲 169 · 生命 145 · 闪电抗性 30 %<br>风暴之戒 · 70级　攻击速度 15 % · 闪电伤害 21<br>风暴之束 · 70级　怒气上限 20 · 闪电抗性 23 %<br>2 件累计 · 70级　闪电伤害 17<br>3 件累计 · 70级　技能消耗减免 25 % · 闪电伤害 17 · whirlwind_chain_lightning Lv.1<br>4 件累计 · 70级　技能消耗减免 25 % · 闪电伤害 17 · whirlwind_chain_lightning Lv.2|
|[观星者](../data/items/sets.json)<br>set_stargazer|4 件 / 常规池|观星者的兜帽　头盔 · 皮帽 · 需求基准 22 · s_star_hood<br>雷暴等级 1 · 生命 8 life · 闪电抗性 15 %<br>观星者的长袍　衣服 · 皮甲 · 需求基准 22 · s_star_robe<br>生命 10 life · 增强防御 20 % · 闪电抗性 20 %<br>观星者的手套　手套 · 皮手套 · 需求基准 22 · s_star_gloves<br>生命 6 life · 法术增强 5 % · 闪电抗性 15 %<br>观星者的星坠　项链 · 护身符 · 需求基准 22 · s_star_orb<br>法术增强 18 % · 施法速度 6 %<br>2 件　+10% 法术增强<br>3 件　感电导电多跳 1 个敌人；弱版特效：雷暴的雷云大一些（+15%）<br>storm_jump · 效果等级 1<br>4 件　完整版特效：雷暴的雷云更大，劈中感电的敌人时再跳一下<br>storm_jump · 效果等级 2<br>观星者的兜帽 · 70级　雷暴等级 1 · 生命 77 · 闪电抗性 23 %<br>观星者的长袍 · 70级　生命 97 · 增强防御 26 % · 闪电抗性 30 %<br>观星者的手套 · 70级　生命 58 · 法术增强 9 % · 闪电抗性 23 %<br>观星者的星坠 · 70级　法术增强 33 % · 施法速度 9 %<br>2 件累计 · 70级　法术增强 18 %<br>3 件累计 · 70级　感电导电 1 · 法术增强 18 % · storm_jump Lv.1<br>4 件累计 · 70级　感电导电 1 · 法术增强 18 % · storm_jump Lv.2|
|[余烬祭司](../data/items/sets.json)<br>set_ember_priest|4 件 / 常规池|余烬祭司的兜帽　头盔 · 皮帽 · 需求基准 26 · s_ember_hood<br>法力回复 50 % · 生命 8 life · 火焰抗性 15 %<br>余烬祭司的长袍　衣服 · 皮甲 · 需求基准 26 · s_ember_robe<br>生命 10 life · 增强防御 20 % · 燃烧伤害 15 %<br>余烬祭司的手套　手套 · 皮手套 · 需求基准 26 · s_ember_gloves<br>技能消耗减免 8 % · 生命 6 life · 火焰抗性 15 %<br>余烬祭司的指环　戒指 · 戒指 · 需求基准 26 · s_ember_ring<br>法力回复 40 % · 法术增强 6 %<br>2 件　+60% 法力回复<br>3 件　+50% 法力回复；弱版特效：火焰法术打死一个敌人回 1.5% 法力（同一下最多算 5 个）<br>ember_kill_mana · 效果等级 1<br>4 件　技能法力消耗 -15%；完整版特效：火焰法术打死一个敌人回 3% 法力（同一下最多算 5 个）<br>ember_kill_mana · 效果等级 2<br>余烬祭司的兜帽 · 70级　法力回复 50 % · 生命 77 · 火焰抗性 23 %<br>余烬祭司的长袍 · 70级　生命 97 · 增强防御 26 % · 燃烧伤害 26 %<br>余烬祭司的手套 · 70级　技能消耗减免 12 % · 生命 58 · 火焰抗性 23 %<br>余烬祭司的指环 · 70级　法力回复 40 % · 法术增强 11 %<br>2 件累计 · 70级　法力回复 60 %<br>3 件累计 · 70级　法力回复 110 % · ember_kill_mana Lv.1<br>4 件累计 · 70级　技能消耗减免 15 % · 法力回复 110 % · ember_kill_mana Lv.2|
|[雷行者](../data/items/sets.json)<br>set_thunder_walker|4 件 / 常规池|雷行者的手套　手套 · 皮手套 · 需求基准 30 · s_walker_gloves<br>攻击速度 10 % · 生命 6 life · 闪电抗性 15 %<br>雷行者的长靴　鞋子 · 轻靴 · 需求基准 30 · s_walker_boots<br>攻击速度 3 % · 移动速度 10 % · 闪电抗性 15 %<br>雷行者的腰带　腰带 · 腰带 · 需求基准 30 · s_walker_sash<br>攻击速度 5 % · 生命 8 life · 冰冷抗性 15 %<br>雷行者的指环　戒指 · 戒指 · 需求基准 30 · s_walker_ring<br>攻击速度 5 % · 施法速度 5 %<br>2 件　+8% 攻击速度<br>3 件　+8% 施法速度；弱版特效：连锁闪电的法力消耗 -25%，每第 5 次多射一条<br>chain_rapid · 效果等级 1<br>4 件　完整版特效：连锁闪电的法力消耗减半，每第 3 次多射一条<br>chain_rapid · 效果等级 2<br>雷行者的手套 · 70级　攻击速度 15 % · 生命 58 · 闪电抗性 23 %<br>雷行者的长靴 · 70级　攻击速度 5 % · 移动速度 13 % · 闪电抗性 23 %<br>雷行者的腰带 · 70级　攻击速度 8 % · 生命 77 · 冰冷抗性 23 %<br>雷行者的指环 · 70级　攻击速度 8 % · 施法速度 8 %<br>2 件累计 · 70级　攻击速度 12 %<br>3 件累计 · 70级　攻击速度 12 % · 施法速度 12 % · chain_rapid Lv.1<br>4 件累计 · 70级　攻击速度 12 % · 施法速度 12 % · chain_rapid Lv.2|
|[送葬人](../data/items/sets.json)<br>set_mourner|4 件 / 常规池|送葬人的兜帽　头盔 · 皮帽 · 需求基准 22 · s_mourn_hood<br>伤害加深等级 1 · 生命 8 life · 冰冷抗性 15 %<br>送葬人的长袍　衣服 · 皮甲 · 需求基准 22 · s_mourn_robe<br>生命 10 life · 增强防御 20 % · 毒素抗性 20 %<br>送葬人的布靴　鞋子 · 轻靴 · 需求基准 22 · s_mourn_gloves<br>生命 6 life · 暴击率 2 % · 火焰抗性 15 %<br>送葬人的念珠　项链 · 护身符 · 需求基准 22 · s_mourn_skull<br>法术增强 18 % · 诅咒范围 15 %<br>2 件　+20% 诅咒时间<br>3 件　+10% 法术增强；弱版特效：一个敌人能同时挂两个诅咒（第二个只挂一半的时间）<br>two_curses · 效果等级 1<br>4 件　完整版特效：一个敌人能同时挂两个诅咒<br>two_curses · 效果等级 2<br>送葬人的兜帽 · 70级　伤害加深等级 1 · 生命 77 · 冰冷抗性 23 %<br>送葬人的长袍 · 70级　生命 97 · 增强防御 26 % · 毒素抗性 30 %<br>送葬人的布靴 · 70级　生命 58 · 暴击率 4 % · 火焰抗性 23 %<br>送葬人的念珠 · 70级　法术增强 33 % · 诅咒范围 23 %<br>2 件累计 · 70级　诅咒时间 30 %<br>3 件累计 · 70级　诅咒时间 30 % · 法术增强 18 % · two_curses Lv.1<br>4 件累计 · 70级　诅咒时间 30 % · 法术增强 18 % · two_curses Lv.2|
|[剑舞者](../data/items/sets.json)<br>set_dancer|4 件 / 常规池|剑舞者的头盔　头盔 · 皮帽 · 需求基准 22 · s_dance_helm<br>增强伤害 8 % · 攻击速度 3 % · 生命 6 life<br>剑舞者的护腕　手套 · 链手套 · 需求基准 22 · s_dance_wrist<br>攻击速度 6 % · 生命 6 life · 暴击率 2 %<br>剑舞者的软靴　鞋子 · 轻靴 · 需求基准 22 · s_dance_boots<br>移动速度 12 % · 生命 6 life · 冰冷抗性 15 %<br>剑舞者的腰带　腰带 · 腰带 · 需求基准 22 · s_dance_sash<br>生命 8 life · 暴击伤害 10 % · 火焰抗性 15 %<br>2 件　+5% 攻击速度<br>3 件　+3% 暴击率；弱版特效：狂乱的层数上限 +1，满层时每 4 下朝前放一道剑气<br>frenzy_more · 效果等级 1<br>4 件　完整版特效：狂乱的层数上限 +2，满层时每 2 下朝前放一道剑气（1.5 倍武器伤害，能穿过一排敌人）<br>frenzy_more · 效果等级 2<br>剑舞者的头盔 · 70级　增强伤害 13 % · 攻击速度 5 % · 生命 58<br>剑舞者的护腕 · 70级　攻击速度 9 % · 生命 58 · 暴击率 4 %<br>剑舞者的软靴 · 70级　移动速度 16 % · 生命 58 · 冰冷抗性 23 %<br>剑舞者的腰带 · 70级　生命 77 · 暴击伤害 15 % · 火焰抗性 23 %<br>2 件累计 · 70级　攻击速度 8 %<br>3 件累计 · 70级　攻击速度 8 % · 暴击率 6 % · frenzy_more Lv.1<br>4 件累计 · 70级　攻击速度 8 % · 暴击率 6 % · frenzy_more Lv.2|
|[流浪者](../data/items/sets.json)<br>set_wanderer|3 件 / 常规池|流浪者的指环　戒指 · 戒指 · 需求基准 16 · s_wander_ring<br>全抗性 8 % · 寻宝 10 %<br>流浪者的护符　项链 · 护身符 · 需求基准 16 · s_wander_charm<br>全抗性 10 % · 生命 6 life<br>流浪者的旧靴　鞋子 · 轻靴 · 需求基准 16 · s_wander_boots<br>移动速度 10 % · 火焰抗性 10 % · 冰冷抗性 10 %<br>2 件　+8% 全抗性；弱版特效：受到某种元素伤害以后，5 秒里这种抗性 +12%（不超过上限）<br>elem_ward · 效果等级 1<br>3 件　完整版特效：受到某种元素伤害以后，5 秒里这种抗性 +25%（不超过上限）<br>elem_ward · 效果等级 2<br>流浪者的指环 · 70级　全抗性 15 % · 寻宝 15 %<br>流浪者的护符 · 70级　全抗性 19 % · 生命 58<br>流浪者的旧靴 · 70级　移动速度 13 % · 火焰抗性 15 % · 冰冷抗性 15 %<br>2 件累计 · 70级　全抗性 15 % · elem_ward Lv.1<br>3 件累计 · 70级　全抗性 15 % · elem_ward Lv.2|
|[骨语者](../data/items/sets.json)<br>set_bone_speaker|4 件 / 常规池|骨语者的长袍　衣服 · 皮甲 · 需求基准 26 · s_bspk_robe<br>生命 10 life · 增强防御 20 % · 冰冷抗性 15 %<br>骨语者的手套　手套 · 皮手套 · 需求基准 26 · s_bspk_gloves<br>施法速度 6 % · 生命 6 life · 毒素抗性 15 %<br>骨语者的骨靴　鞋子 · 轻靴 · 需求基准 26 · s_bspk_boots<br>移动速度 10 % · 生命 6 life · 火焰抗性 15 %<br>骨语者的骨笛　项链 · 护身符 · 需求基准 26 · s_bspk_flute<br>法术增强 14 % · 骨矛等级 1<br>2 件　+10% 法术增强<br>3 件　投射技能多射 1 发；弱版特效：骨矛出手时 12% 几率紧跟着再射一根<br>bone_echo · 效果等级 1<br>4 件　完整版特效：骨矛出手时 25% 几率紧跟着再射一根<br>bone_echo · 效果等级 2<br>骨语者的长袍 · 70级　生命 97 · 增强防御 26 % · 冰冷抗性 23 %<br>骨语者的手套 · 70级　施法速度 9 % · 生命 58 · 毒素抗性 23 %<br>骨语者的骨靴 · 70级　移动速度 13 % · 生命 58 · 火焰抗性 23 %<br>骨语者的骨笛 · 70级　法术增强 25 % · 骨矛等级 1<br>2 件累计 · 70级　法术增强 18 %<br>3 件累计 · 70级　多射一发 1 · 法术增强 18 % · bone_echo Lv.1<br>4 件累计 · 70级　多射一发 1 · 法术增强 18 % · bone_echo Lv.2|
|[守夜人](../data/items/sets.json)<br>set_night_watch|4 件 / 常规池|守夜人的兜帽　头盔 · 皮帽 · 需求基准 24 · s_watch_hood<br>法力回复 20 % · 生命 8 life · 冰冷抗性 15 %<br>守夜人的手套　手套 · 皮手套 · 需求基准 24 · s_watch_gloves<br>技能消耗减免 8 % · 生命 6 life · 闪电抗性 15 %<br>守夜人的腰绳　腰带 · 腰带 · 需求基准 24 · s_watch_sash<br>法力回复 10 % · 生命 8 life · 火焰抗性 15 %<br>守夜人的指环　戒指 · 戒指 · 需求基准 24 · s_watch_ring<br>法力回复 15 % · 法术增强 6 %<br>2 件　+25% 法力回复<br>3 件　技能法力消耗 -10%；弱版特效：白骨法术、尸爆打死一个敌人回 1.5% 法力（同一下最多算 5 个）<br>watch_kill_mana · 效果等级 1<br>4 件　完整版特效：白骨法术、尸爆打死一个敌人回 3% 法力（同一下最多算 5 个）<br>watch_kill_mana · 效果等级 2<br>守夜人的兜帽 · 70级　法力回复 20 % · 生命 77 · 冰冷抗性 23 %<br>守夜人的手套 · 70级　技能消耗减免 12 % · 生命 58 · 闪电抗性 23 %<br>守夜人的腰绳 · 70级　法力回复 10 % · 生命 77 · 火焰抗性 23 %<br>守夜人的指环 · 70级　法力回复 15 % · 法术增强 11 %<br>2 件累计 · 70级　法力回复 25 %<br>3 件累计 · 70级　技能消耗减免 12 % · 法力回复 25 % · watch_kill_mana Lv.1<br>4 件累计 · 70级　技能消耗减免 12 % · 法力回复 25 % · watch_kill_mana Lv.2|
|[亡军统帅](../data/items/sets.json)<br>set_legion|4 件 / 常规池|亡军统帅的骨冠　头盔 · 皮帽 · 需求基准 30 · s_legion_crown<br>骷髅战士等级 1 · 生命 8 life · 毒素抗性 15 %<br>亡军统帅的战袍　衣服 · 皮甲 · 需求基准 30 · s_legion_robe<br>生命 10 life · 增强防御 20 % · 召唤物生命 15 %<br>亡军统帅的长靴　鞋子 · 轻靴 · 需求基准 30 · s_legion_boots<br>召唤物攻击速度 4 % · 生命 6 life · 召唤物生命 10 %<br>亡军统帅的兵符　项链 · 护身符 · 需求基准 30 · s_legion_seal<br>召唤物伤害 10 % · 召唤物吸血 3 %<br>2 件　+8% 召唤物伤害<br>3 件　+20% 召唤物生命，召唤物打中回 5% 伤害的生命；弱版特效：骷髅战士上限 +1<br>legion_count · 效果等级 1<br>4 件　完整版特效：骷髅战士、骷髅弓手上限各 +1<br>legion_count · 效果等级 2<br>亡军统帅的骨冠 · 70级　骷髅战士等级 1 · 生命 77 · 毒素抗性 23 %<br>亡军统帅的战袍 · 70级　生命 97 · 增强防御 26 % · 召唤物生命 28 %<br>亡军统帅的长靴 · 70级　召唤物攻击速度 6 % · 生命 58 · 召唤物生命 19 %<br>亡军统帅的兵符 · 70级　召唤物伤害 19 % · 召唤物吸血 3 %<br>2 件累计 · 70级　召唤物伤害 15 %<br>3 件累计 · 70级　召唤物伤害 15 % · 召唤物吸血 5 % · 召唤物生命 37 % · legion_count Lv.1<br>4 件累计 · 70级　召唤物伤害 15 % · 召唤物吸血 5 % · 召唤物生命 37 % · legion_count Lv.2|
|[守锁人](../data/items/sets.json)<br>set_lockkeeper|4 件 / 专属|守锁人的血冠　头盔 · 恶魔头盔 · 需求基准 66 · s_lock_crown<br>生命 11 life · 暴击率 4 % · 火焰抗性 25 %<br>定向掉落 echo_blood_queen 50%<br>守锁人的骨甲　衣服 · 圣甲 · 需求基准 66 · s_lock_mail<br>生命 12 life · 增强防御 35 % · 冰冷抗性 25 %<br>定向掉落 echo_bone_king 50%<br>守锁人的炉手　手套 · 巨人之握 · 需求基准 66 · s_lock_grip<br>生命 10 life · 暴击率 4 % · 闪电抗性 25 %<br>定向掉落 echo_furnace_lord 50%<br>守锁人的门靴　鞋子 · 巨人之靴 · 需求基准 66 · s_lock_boots<br>移动速度 18 % · 生命 10 life · 毒素抗性 25 %<br>定向掉落 echo_thousand_face 50%<br>2 件　+10% 全抗性<br>3 件　所有技能 +1 级；弱版特效：每 10 秒，下一次打中敌人时留下一个回响，0.5 秒后在原地再打一下（伤害一半）<br>echo_strike · 效果等级 1<br>4 件　完整版特效：每 6 秒，下一次打中敌人时留下一个回响，0.5 秒后在原地再打一下（伤害一半）<br>echo_strike · 效果等级 2<br>守锁人的血冠 · 70级　生命 87 · 暴击率 4 % · 火焰抗性 25 %<br>守锁人的骨甲 · 70级　生命 95 · 增强防御 35 % · 冰冷抗性 25 %<br>守锁人的炉手 · 70级　生命 79 · 暴击率 4 % · 闪电抗性 25 %<br>守锁人的门靴 · 70级　移动速度 18 % · 生命 79 · 毒素抗性 25 %<br>2 件累计 · 70级　全抗性 10 %<br>3 件累计 · 70级　全部技能 1 · 全抗性 10 % · echo_strike Lv.1<br>4 件累计 · 70级　全部技能 1 · 全抗性 10 % · echo_strike Lv.2|

## 暗金

|名称 / ID|分类|规则与参数|
|---|---|---|
|[屠夫之刃](../data/items/uniques.json)<br>u_butcher|武器 / 常规池|底材　手斧 / axe_1<br>需求基准　6<br>原始区间　增强伤害 40～60 % · 生命偷取 4～6 %<br>特效　击杀时回复生命<br>标注来源　獠牙（主要）<br>定向来源　boss_tusk 偏好 4%|
|[墓守之盾](../data/items/uniques.json)<br>u_tombward|副手 / 常规池|底材　大盾 / tower_1<br>需求基准　10<br>原始区间　增强防御 30～40 % · 生命 6～8 life · 格挡率 6～8 %<br>特效　格挡时反击周围敌人<br>标注来源　血之女王（主要）<br>定向来源　boss_blood_queen 偏好 4%|
|[碎骨者](../data/items/uniques.json)<br>u_bonecrusher|武器 / 常规池|底材　巨锤 / maul_1<br>需求基准　12<br>原始区间　增强伤害 30～45 % · 暴击伤害 20～30 %<br>特效　重击击退的敌人撞墙时受到伤害<br>标注来源　掘墓人（主要）<br>定向来源　boss_gravedigger 偏好 4%|
|[血之女王的指环](../data/items/uniques.json)<br>u_queenring|戒指 / 专属|底材　丹的婚戒 / ring<br>需求基准　13<br>原始区间　生命偷取 4～6 % · 生命 9～14 life · 暴击率 3～5 %<br>特效　生命低于 30% 时伤害提高<br>标注来源　只从血之女王掉落<br>定向来源　boss_blood_queen 专属 8%|
|[风行者](../data/items/uniques.json)<br>u_windwalker|鞋子 / 常规池|底材　重靴 / boots_2<br>需求基准　18<br>原始区间　移动速度 20～25 % · 护甲 7～11 armor<br>特效　跳斩落地后可以立即再跳一次<br>标注来源　骸骨君王（主要）<br>定向来源　boss_bone_king 偏好 4%|
|[贪婪之眼](../data/items/uniques.json)<br>u_greedeye|项链 / 常规池|底材　护身符 / amulet<br>需求基准　20<br>原始区间　寻宝 30～50 % · 金币获取 40～60 %<br>标注来源　全地图|
|[熔岩之心](../data/items/uniques.json)<br>u_lavaheart|武器 / 常规池|底材　斩月斧 / greataxe_2<br>需求基准　22<br>原始区间　增强伤害 55～75 % · 火焰伤害 5～7 hit<br>特效　地裂留下燃烧的地面<br>标注来源　全地图|
|[不眠者护手](../data/items/uniques.json)<br>u_sleepless|手套 / 常规池|底材　铁护手 / gauntlets_2<br>需求基准　25<br>原始区间　攻击速度 10～14 % · 击中获得怒气 2～3<br>特效　旋风斩命中获得怒气<br>标注来源　熔炉之主（主要）<br>定向来源　boss_furnace_lord 偏好 4%|
|[战神之冠](../data/items/uniques.json)<br>u_wargodcrown|头盔 / 常规池|底材　恶魔头盔 / bonehelm_3<br>需求基准　32<br>原始区间　战吼等级 2～3 · 生命 10～15 life<br>特效　击杀时有几率自动战吼（只让周围敌人破甲）<br>标注来源　全地图|
|[狂战之心](../data/items/uniques.json)<br>u_berserkheart|衣服 / 常规池|底材　圣甲 / chain_3<br>需求基准　38<br>原始区间　增强防御 100～140 % · 全部技能 1<br>特效　怒气不会自然衰减<br>标注来源　全地图|
|[獠牙骨颅](../data/items/uniques.json)<br>u_tusk_skull|副手 / 专属|底材　旧骨颅 / skull_1<br>需求基准　6<br>原始区间　法术增强 10～15 % · 投射伤害 8～12 % · 施法速度 4～6 %<br>特效　骨牙多喷 2 颗，扇形收窄<br>标注来源　只从獠牙掉落<br>定向来源　boss_tusk 专属 8%|
|[余烬魔杖](../data/items/uniques.json)<br>u_ember_wand|武器 / 常规池|底材　白蜡魔杖 / wand_1<br>需求基准　6<br>原始区间　法术增强 12～18 % · 燃烧伤害 15～25 % · 施法速度 4～6 %<br>特效　魔弹打中时点燃 1 层<br>标注来源　獠牙（主要）<br>定向来源　boss_tusk 偏好 4%|
|[守墓人的冰灯](../data/items/uniques.json)<br>u_warden_lamp|副手 / 专属|底材　水晶球 / orb_1<br>需求基准　12<br>原始区间　法术增强 12～20 % · 冻住几率 4～6 % · 范围伤害 8～12 %<br>特效　冻住的敌人死时碎开，伤害周围的敌人并让它们冰冷<br>标注来源　只从掘墓人掉落<br>定向来源　boss_gravedigger 专属 8%|
|[掘墓人的腰绳](../data/items/uniques.json)<br>u_digger_cord|腰带 / 常规池|底材　腰带 / sash_1<br>需求基准　11<br>原始区间　生命 8～12 life · 增强防御 15～25 % · 毒素抗性 12～18 %<br>特效　战斗中身边 3 秒没有尸体时，在脚下掘出一具<br>标注来源　掘墓人（主要）<br>定向来源　boss_gravedigger 偏好 4%|
|[腐血战带](../data/items/uniques.json)<br>u_rotblood_belt|腰带 / 专属|底材　链腰带 / girdle_1<br>需求基准　15<br>原始区间　生命 8～12 life · 暴击伤害 10～15 % · 毒素抗性 12～18 %<br>特效　生命低于一半时生命偷取翻倍<br>标注来源　只从溃腐之母掉落<br>定向来源　boss_rot_mother 专属 8%|
|[腐血骨颅](../data/items/uniques.json)<br>u_rotblood_skull|副手 / 常规池|底材　旧骨颅 / skull_1<br>需求基准　14<br>原始区间　法术增强 12～18 % · 范围伤害 10～15 % · 诅咒范围 10～15 %<br>特效　尸爆留下一摊腐血，持续伤害站在里面的敌人<br>标注来源　溃腐之母（主要）<br>定向来源　boss_rot_mother 偏好 4%|
|[溃疮手套](../data/items/uniques.json)<br>u_festering_gloves|手套 / 常规池|底材　皮手套 / gloves_1<br>需求基准　14<br>原始区间　生命 6～9 life · 暴击率 2～3 % · 火焰抗性 12～18 %<br>特效　燃烧的敌人死时，把燃烧传给附近的一个敌人<br>标注来源　溃腐之母（主要）<br>定向来源　boss_rot_mother 偏好 4%|
|[血契念珠](../data/items/uniques.json)<br>u_bloodpact_beads|项链 / 常规池|底材　护身符 / amulet<br>需求基准　16<br>原始区间　召唤物伤害 4～7 % · 生命 8～12 life · 全抗性 6～10 %<br>特效　献祭炸开时，回复这只骷髅最大生命 25% 的生命<br>标注来源　血之女王（主要）<br>定向来源　boss_blood_queen 偏好 4%|
|[溺钩](../data/items/uniques.json)<br>u_drownhook|武器 / 专属|底材　手斧 / axe_1<br>需求基准　19<br>原始区间　增强伤害 50～70 % · 生命偷取 3～5 % · 击中获得怒气 2～3<br>特效　链斧勾住普通敌人时，把它身边的一个也拖过来（多一份伤害和怒气）<br>标注来源　只从溺钩掉落<br>定向来源　boss_drown_hook 专属 8%|
|[潮汐法球](../data/items/uniques.json)<br>u_tide_orb|副手 / 常规池|底材　水晶球 / orb_1<br>需求基准　20<br>原始区间　法术增强 18～26 % · 冻住几率 6～9 % · 施法速度 6～9 %<br>特效　冰锥打中冰冷的敌人会把它冻住（精英、Boss 几率低）<br>标注来源　溺钩（主要）<br>定向来源　boss_drown_hook 偏好 4%|
|[沉城骨杖](../data/items/uniques.json)<br>u_sunken_wand|武器 / 常规池|底材　白蜡魔杖 / wand_1<br>需求基准　20<br>原始区间　法术增强 18～26 % · 投射伤害 12～18 % · 范围伤害 12～18 %<br>特效　骨矛穿过尸体时把它炸开（按尸爆的一半算）<br>标注来源　溺钩（主要）<br>定向来源　boss_drown_hook 偏好 4%|
|[闸门之靴](../data/items/uniques.json)<br>u_sluice_boots|鞋子 / 专属|底材　轻靴 / boots_1<br>需求基准　20<br>原始区间　移动速度 12～16 % · 冰冷抗性 15～25 % · 生命 7～10 life<br>特效　传送落地时炸开一圈寒气，推开身边的敌人并让它们冰冷<br>标注来源　只从铁颚掉落<br>定向来源　boss_iron_jaw 专属 8%|
|[闸工铁拳](../data/items/uniques.json)<br>u_sluice_fists|手套 / 常规池|底材　链手套 / gauntlets_1<br>需求基准　20<br>原始区间　攻击速度 8～12 % · 生命 7～10 life · 增强防御 20～30 %<br>特效　怒斩以后护甲归零的那几秒里，生命偷取 +8%<br>标注来源　铁颚（主要）<br>定向来源　boss_iron_jaw 偏好 4%|
|[溺亡弓手的指骨](../data/items/uniques.json)<br>u_drowned_knuckle|戒指 / 常规池|底材　丹的婚戒 / ring<br>需求基准　21<br>原始区间　召唤物伤害 6～8 % · 暴击率 2～3 % · 怒气上限 7～12<br>特效　骷髅弓手的箭多穿透一个敌人，射中让敌人减速<br>标注来源　铁颚（主要）<br>定向来源　boss_iron_jaw 偏好 4%|
|[骸骨王冠](../data/items/uniques.json)<br>u_boneking_crown|头盔 / 专属|底材　骨盔 / bonehelm_1<br>需求基准　22<br>原始区间　骷髅战士等级 1～2 · 召唤物生命 10～18 % · 生命 8～12 life<br>特效　骷髅战士多一只，举着盾：正面受到的伤害减半<br>标注来源　只从骸骨君王掉落<br>定向来源　boss_bone_king 专属 8%|
|[守陵人的权杖](../data/items/uniques.json)<br>u_warden_scepter|武器 / 常规池|底材　木杖 / staff_1<br>需求基准　22<br>原始区间　法术增强 22～32 % · 冰晶塔等级 1～2 · 施法速度 8～12 %<br>特效　冰晶塔最多 3 座，冰片会穿透<br>标注来源　骸骨君王（主要）<br>定向来源　boss_bone_king 偏好 4%|
|[灼喉巨斧](../data/items/uniques.json)<br>u_throat_axe|武器 / 专属|底材　巨斧 / greataxe_1<br>需求基准　23<br>原始区间　增强伤害 45～65 % · 暴击伤害 15～25 % · 火焰伤害 3～6 hit<br>特效　怒斩劈过的地上留一道火，怒气花得越多火烧得越久<br>标注来源　只从灼喉掉落<br>定向来源　boss_burn_throat 专属 8%|
|[喷火者腰带](../data/items/uniques.json)<br>u_flamer_belt|腰带 / 常规池|底材　腰带 / sash_1<br>需求基准　24<br>原始区间　生命 8～12 life · 火焰抗性 20～30 % · 暴击伤害 12～20 %<br>特效　烈焰喷射喷得更远<br>标注来源　灼喉（主要）<br>定向来源　boss_burn_throat 偏好 4%|
|[灼骨颅](../data/items/uniques.json)<br>u_scorch_skull|副手 / 常规池|底材　旧骨颅 / skull_1<br>需求基准　24<br>原始区间　法术增强 20～28 % · 范围伤害 14～20 % · 施法速度 6～9 %<br>特效　骨灵炸开的范围变大，炸完分出两个小骨灵<br>标注来源　灼喉（主要）<br>定向来源　boss_burn_throat 偏好 4%|
|[铁砧之心](../data/items/uniques.json)<br>u_anvil_heart|衣服 / 专属|底材　链甲 / chain_1<br>需求基准　25<br>原始区间　生命 9～12 life · 召唤物生命 14～21 % · 增强防御 25～35 %<br>特效　骨魔像捶地时溅出火花伤害身边的敌人，被打碎时炸开<br>标注来源　只从铁砧掉落<br>定向来源　boss_anvil_boss 专属 8%|
|[铁砧之锤](../data/items/uniques.json)<br>u_anvil_hammer|武器 / 常规池|底材　钉锤 / mace_1<br>需求基准　26<br>原始区间　增强伤害 35～55 % · 攻击速度 8～12 % · 暴击率 3～4 %<br>特效　处决砍死目标时砸出一圈震波，晕住身边的普通敌人<br>标注来源　铁砧（主要）<br>定向来源　boss_anvil_boss 偏好 4%|
|[坠火项链](../data/items/uniques.json)<br>u_meteor_amulet|项链 / 常规池|底材　护身符 / amulet<br>需求基准　26<br>原始区间　法术增强 8～14 % · 流星等级 1～2 · 全抗性 8～12 %<br>特效　流星落地的火更大、烧得更久<br>标注来源　铁砧（主要）<br>定向来源　boss_anvil_boss 偏好 4%|
|[炉主的冠冕](../data/items/uniques.json)<br>u_furnace_crown|头盔 / 专属|底材　皮帽 / cap_1<br>需求基准　26<br>原始区间　燃尽等级 1～2 · 生命 9～12 life · 技能消耗减免 6～9 %<br>特效　燃尽炸到的敌人重新点燃一层<br>标注来源　只从熔炉之主掉落<br>定向来源　boss_furnace_lord 专属 8%|
|[风箱手套](../data/items/uniques.json)<br>u_bellows_gloves|手套 / 常规池|底材　皮手套 / gloves_1<br>需求基准　26<br>原始区间　召唤物攻击速度 8～12 % · 生命 8～11 life · 火焰抗性 15～25 %<br>特效　挂诅咒时把那一圈的普通敌人往中间吸<br>标注来源　熔炉之主（主要）<br>定向来源　boss_furnace_lord 偏好 4%|
|[千面之镜](../data/items/uniques.json)<br>u_mirror_orb|副手 / 专属|底材　水晶球 / orb_1<br>需求基准　27<br>原始区间　法术增强 20～28 % · 施法速度 6～9 % · 感电导电 1<br>特效　连锁闪电跳到最后一个敌人时留下一个假身，几秒里每秒电一下身边的敌人<br>标注来源　只从千面掉落<br>定向来源　boss_thousand_face 专属 8%|
|[虚影之刃](../data/items/uniques.json)<br>u_phantom_blade|武器 / 常规池|底材　短剑 / sword_1<br>需求基准　27<br>原始区间　增强伤害 35～55 % · 攻击速度 8～12 % · 暴击率 3～4 %<br>特效　狂乱满层时，身后的虚影跟着砍一刀（伤害减半）<br>标注来源　千面（主要）<br>定向来源　boss_thousand_face 偏好 4%|
|[无面者](../data/items/uniques.json)<br>u_faceless|头盔 / 常规池|底材　骨盔 / bonehelm_1<br>需求基准　27<br>原始区间　尸变等级 1～2 · 生命 9～12 life · 诅咒时间 15～25 %<br>特效　尸变站起来的骷髅最多 4 只、站得更久<br>标注来源　千面（主要）<br>定向来源　boss_thousand_face 偏好 4%|
|[深渊之戒](../data/items/uniques.json)<br>u_abyss_ring|戒指 / 专属|底材　丹的婚戒 / ring<br>需求基准　28<br>原始区间　全部技能 1 · 全抗性 10～15 % · 暴击率 3～4 %<br>特效　打倒精英、冠军、Boss 以后 6 秒里伤害提高 20%<br>标注来源　只从暗黑之神掉落<br>定向来源　boss_dark_god 专属 8%|
|[三色法杖](../data/items/uniques.json)<br>u_tri_staff|武器 / 常规池|底材　木杖 / staff_1<br>需求基准　40<br>原始区间　法术增强 25～30 % · 施法速度 8～12 % · 暴击率 3～4 %<br>特效　换一系施法时，这一招打中的同时挂上另外两系的状态（点燃、冰冷、感电）<br>标注来源　暗黑之神（主要）<br>定向来源　boss_dark_god 偏好 4%|
|[万骨长袍](../data/items/uniques.json)<br>u_bone_robe|衣服 / 常规池|底材　链甲 / chain_1<br>需求基准　40<br>原始区间　召唤物生命 18～24 % · 生命 9～12 life · 增强防御 25～35 %<br>特效　骷髅战士、骷髅弓手的上限各多一只<br>标注来源　暗黑之神（主要）<br>定向来源　boss_dark_god 偏好 4%|
|[旅人之靴](../data/items/uniques.json)<br>u_traveler_boots|鞋子 / 常规池|底材　轻靴 / boots_1<br>需求基准　14<br>原始区间　移动速度 10～15 % · 全抗性 6～10 % · 生命 5～7 life<br>标注来源　全地图|
|[拾荒者的口袋](../data/items/uniques.json)<br>u_scavenger_pouch|腰带 / 常规池|底材　腰带 / sash_1<br>需求基准　18<br>原始区间　寻宝 15～25 % · 金币获取 25～40 % · 生命 5～8 life<br>标注来源　全地图|
|[断锁者](../data/items/uniques.json)<br>u_lockbreaker|武器 / 专属|底材　巨神之剑 / greatsword_3<br>需求基准　66<br>原始区间　增强伤害 55～80 % · 暴击伤害 25～40 % · 攻击速度 10～15 %<br>特效　打中精英、冠军、Boss 时叠一层裂锁：每层受到的伤害 +3%，最多 10 层，5 秒不打就散<br>标注来源　只从暗黑之神的回响掉落<br>定向来源　echo_dark_god 专属 50%|
|[门后之星](../data/items/uniques.json)<br>u_beyond_star|副手 / 专属|底材　永夜之眼 / orb_3<br>需求基准　66<br>原始区间　法术增强 32～50 % · 施法速度 12～18 % · 暴击率 4～7 %<br>特效　每第 10 个元素法术伤害 ×3，打中时火、冰、电三种状态一起挂上<br>标注来源　只从暗黑之神的回响掉落<br>定向来源　echo_dark_god 专属 50%|
|[守门人的骨](../data/items/uniques.json)<br>u_gatekeeper_bone|副手 / 专属|底材　亡语骨颅 / skull_3<br>需求基准　66<br>原始区间　召唤物伤害 24～38 % · 召唤物生命 24～38 % · 召唤物攻击速度 12～18 %<br>特效　骷髅战士、骷髅弓手被打碎 3 秒后在原地重新站起来（每 4 秒最多一只）<br>标注来源　只从暗黑之神的回响掉落<br>定向来源　echo_dark_god 专属 50%|
|[卫城长枪](../data/items/uniques.json)<br>u_citadel_lance|武器 / 专属|底材　斩首剑 / greatsword_2<br>需求基准　22<br>原始区间　增强伤害 80～110 % · 生命 6～10 life · 全抗性 8～12 %<br>标注来源　任务「最后的卫兵」<br>定向来源　任务 最后的卫兵|
|[邮差的铜铃](../data/items/uniques.json)<br>u_postman_bell|项链 / 专属|底材　护身符 / amulet<br>需求基准　22<br>原始区间　生命 10～13 life · 全抗性 10～14 % · 寻宝 15～25 %<br>标注来源　长线「未寄出的信」<br>定向来源　任务 未寄出的信|
|[吉姆的矿灯](../data/items/uniques.json)<br>u_jim_lamp|项链 / 专属|底材　护身符 / amulet<br>需求基准　30<br>原始区间　生命 9～12 life · 全抗性 12～16 % · 寻宝 15～25 %<br>标注来源　长线「老风箱」<br>定向来源　任务 老风箱|
|[守门人的钟舌](../data/items/uniques.json)<br>u_bell_tongue|项链 / 专属|底材　护身符 / amulet<br>需求基准　36<br>原始区间　生命 9～11 life · 全抗性 14～18 % · 寻宝 20～30 %<br>标注来源　长线「最后的钟」<br>定向来源　任务 最后的钟|
|[霜鬃传承之冠](../data/items/uniques.json)<br>u_frostmane_crown|头盔 / 专属|底材　恶魔头盔 / bonehelm_3<br>需求基准　36<br>原始区间　生命 10～13 life · 增强伤害 20～30 % · 全抗性 10～15 %<br>标注来源　狂战士长线「霜鬃部族的圣物」集齐<br>定向来源　霜鬃部族的圣物|
|[导师的星盘](../data/items/uniques.json)<br>u_mentor_astrolabe|项链 / 专属|底材　护身符 / amulet<br>需求基准　36<br>原始区间　法术增强 20～30 % · 怒气上限 30～45 · 全抗性 10～15 %<br>标注来源　法师长线「导师的刻印石板」<br>定向来源　导师的刻印石板|
|[守夜人的长明骨颅](../data/items/uniques.json)<br>u_vigil_skull|副手 / 专属|底材　亡语骨颅 / skull_3<br>需求基准　36<br>原始区间　召唤物伤害 14～21 % · 怒气上限 30～45 · 全抗性 10～15 %<br>标注来源　死灵长线「守夜人的骨铃」<br>定向来源　守夜人的骨铃|
|[誓约之剑](../data/items/uniques.json)<br>u_oathblade|武器 / 专属|底材　短剑 / sword_1<br>需求基准　8<br>原始区间　增强伤害 50～70 % · 生命 9～14 life · 全抗性 5～8 %<br>标注来源　任务「老兵的誓言」<br>定向来源　任务 老兵的誓言|
|[银誓念珠](../data/items/uniques.json)<br>u_silverrosary|项链 / 专属|底材　护身符 / amulet<br>需求基准　12<br>原始区间　生命 11～15 life · 全抗性 10～12 % · 生命偷取 2～3 %<br>标注来源　任务「塞拉菲娜的日记」<br>定向来源　任务 塞拉菲娜的日记|
|[盐婆的盐勺](../data/items/uniques.json)<br>u_salt_ladle|武器 / 专属|底材　战锤 / mace_2<br>需求基准　33<br>原始区间　增强伤害 45～60 % · 冰冷伤害 3～5 hit · 暴击伤害 12～18 %<br>特效　击中让敌人冰冷 2 秒；打冰冷的敌人伤害 +15%<br>标注来源　只从盐婆掉落<br>定向来源　boss_salt_hag 专属 8%|
|[盐晶法球](../data/items/uniques.json)<br>u_brine_orb|副手 / 常规池|底材　星辉法球 / orb_2<br>需求基准　34<br>原始区间　法术增强 18～24 % · 冻住几率 5～8 % · 施法速度 5～7 %<br>标注来源　盐婆（主要）<br>定向来源　boss_salt_hag 偏好 4%|
|[腌过的骨颅](../data/items/uniques.json)<br>u_pickled_skull|副手 / 常规池|底材　刻纹骨颅 / skull_2<br>需求基准　34<br>原始区间　召唤物生命 15～20 % · 召唤物伤害 10～14 % · 冰冷抗性 15～20 %<br>标注来源　盐婆（主要）<br>定向来源　boss_salt_hag 偏好 4%|
|[晚钟](../data/items/uniques.json)<br>u_late_bell|武器 / 专属|底材　骨杖 / staff_2<br>需求基准　34<br>原始区间　法术增强 25～32 % · 范围伤害 8～12 % · 施法速度 6～8 %<br>特效　每第 6 次施法敲响一声钟：身边 3 格的敌人晕 1 秒，受到法术伤害<br>标注来源　只从报潮人埃里克掉落<br>定向来源　boss_tide_caller 专属 8%|
|[醉步护手](../data/items/uniques.json)<br>u_drunk_grip|手套 / 常规池|底材　铁护手 / gauntlets_2<br>需求基准　35<br>原始区间　攻击速度 8～11 % · 暴击伤害 10～14 % · 生命 6～9 life<br>标注来源　报潮人埃里克（主要）<br>定向来源　boss_tide_caller 偏好 4%|
|[报潮人的蓝外套](../data/items/uniques.json)<br>u_blue_coat|衣服 / 常规池|底材　镶钉甲 / leather_2<br>需求基准　35<br>原始区间　召唤物生命 12～16 % · 生命 8～11 life · 冰冷抗性 15～20 %<br>标注来源　报潮人埃里克（主要）<br>定向来源　boss_tide_caller 偏好 4%|
|[被献者的名册](../data/items/uniques.json)<br>u_roll_of_names|副手 / 专属|底材　亡语骨颅 / skull_3<br>需求基准　40<br>原始区间　召唤物伤害 14～20 % · 骷髅战士等级 1～2 · 召唤物吸血 2～3 %<br>特效　骷髅倒下时原地涌起一根水柱，冲击身边的敌人<br>标注来源　只从潮主奥德温掉落<br>定向来源　boss_tide_lord 专属 8%|
|[城主的长剑](../data/items/uniques.json)<br>u_lord_blade|武器 / 常规池|底材　斩首剑 / greatsword_2<br>需求基准　41<br>原始区间　增强伤害 50～65 % · 暴击率 3～4 % · 全抗性 8～12 %<br>标注来源　潮主奥德温（主要）<br>定向来源　boss_tide_lord 偏好 4%|
|[潮主的戒指](../data/items/uniques.json)<br>u_tide_ring|戒指 / 常规池|底材　丹的婚戒 / ring<br>需求基准　41<br>原始区间　法术增强 9～13 % · 法力回复 15～20 % · 冰冷抗性 15～20 %<br>标注来源　潮主奥德温（主要）<br>定向来源　boss_tide_lord 偏好 4%|
|[老鲁的罗盘](../data/items/uniques.json)<br>u_lu_compass|项链 / 专属|底材　护身符 / amulet<br>需求基准　36<br>原始区间　移动速度 8～12 % · 寻宝 20～30 % · 全抗性 10～14 % · 全部技能 1<br>标注来源　长线「一条船」<br>定向来源　任务 一条船|
|[卡缅的钱袋](../data/items/uniques.json)<br>u_kamen_purse|副手 / 专属|底材　永夜之眼 / orb_3<br>需求基准　45<br>原始区间　法术增强 20～26 % · 暴击率 3～4 % · 冰冷抗性 15～20 %<br>特效　法术暴击时迸出一把冰钱，弹到身边最多 4 个敌人：冰冷，受到法术伤害<br>标注来源　只从卡缅掉落<br>定向来源　boss_kamen 专属 8%|
|[商队的秤砣](../data/items/uniques.json)<br>u_caravan_weight|武器 / 常规池|底材　泰坦之锤 / maul_3<br>需求基准　47<br>原始区间　增强伤害 55～70 % · 暴击伤害 12～16 % · 冰冷抗性 15～20 %<br>标注来源　卡缅（主要）<br>定向来源　boss_kamen 偏好 4%|
|[账房先生的皮袄](../data/items/uniques.json)<br>u_clerk_coat|衣服 / 常规池|底材　镶钉甲 / leather_2<br>需求基准　46<br>原始区间　召唤物生命 14～18 % · 召唤物攻击速度 5～7 % · 冰冷抗性 15～20 %<br>标注来源　卡缅（主要）<br>定向来源　boss_kamen 偏好 4%|
|[白喉的獠牙](../data/items/uniques.json)<br>u_whitethroat_fang|副手 / 专属|底材　亡语骨颅 / skull_3<br>需求基准　46<br>原始区间　召唤物伤害 14～18 % · 召唤物攻击速度 6～8 % · 召唤物生命 10～14 %<br>特效　骷髅战士每打中 6 次嚎叫一声：身边的敌人晕眩 0.8 秒并受到伤害<br>标注来源　只从白喉掉落<br>定向来源　boss_whitethroat 专属 8%|
|[狼皮护手](../data/items/uniques.json)<br>u_wolf_grip|手套 / 常规池|底材　巨人之握 / gauntlets_3<br>需求基准　47<br>原始区间　攻击速度 8～11 % · 暴击率 2～3 % · 生命 8～11 life<br>标注来源　白喉（主要）<br>定向来源　boss_whitethroat 偏好 4%|
|[狼道的火把](../data/items/uniques.json)<br>u_wolf_torch|武器 / 常规池|底材　巫妖魔杖 / wand_3<br>需求基准　47<br>原始区间　法术增强 22～28 % · 燃烧伤害 10～14 % · 施法速度 5～7 %<br>标注来源　白喉（主要）<br>定向来源　boss_whitethroat 偏好 4%|
|[瓦西里的斧](../data/items/uniques.json)<br>u_vasily_axe|武器 / 专属|底材　狂暴之斧 / axe_3<br>需求基准　48<br>原始区间　增强伤害 60～75 % · 攻击速度 6～8 % · 冰冷抗性 15～20 %<br>特效　每第 6 次攻击命中，朝敌人甩出一把斧头，穿过路上所有敌人<br>标注来源　只从向导瓦西里掉落<br>定向来源　boss_vasily 专属 8%|
|[向导的灯](../data/items/uniques.json)<br>u_guide_lamp|项链 / 常规池|底材　护身符 / amulet<br>需求基准　49<br>原始区间　法术增强 10～14 % · 法力回复 15～20 % · 冰冷抗性 15～20 %<br>标注来源　向导瓦西里（主要）<br>定向来源　boss_vasily 偏好 4%|
|[向导的背绳](../data/items/uniques.json)<br>u_carry_rope|腰带 / 常规池|底材　魔皮腰带 / sash_3<br>需求基准　49<br>原始区间　召唤物生命 12～16 % · 召唤物伤害 8～12 % · 生命 8～11 life<br>标注来源　向导瓦西里（主要）<br>定向来源　boss_vasily 偏好 4%|
|[翻山人的靴子](../data/items/uniques.json)<br>u_pass_boots|鞋子 / 专属|底材　暗影之靴 / boots_3<br>需求基准　48<br>原始区间　移动速度 10～14 % · 全抗性 10～14 % · 寻宝 15～25 % · 生命 8～11 life<br>标注来源　长线「路标」<br>定向来源　任务 路标|
|[炎魔之心](../data/items/uniques.json)<br>u_ember_heart|副手 / 专属|底材　永夜之眼 / orb_3<br>需求基准　45<br>原始区间　法术增强 18～24 % · 火球等级 1～2 · 燃烧伤害 10～14 %<br>特效　每第 5 发火球术变成炎魔巨火球：爆炸范围、伤害翻倍，炸到的点燃 3 层<br>标注来源　只从火焰恶魔掉落<br>定向来源　boss_fire_demon 专属 8%|
|[潮汐之盾](../data/items/uniques.json)<br>u_tide_shield|副手 / 专属|底材　塔盾 / tower_2<br>需求基准　45<br>原始区间　增强防御 40～55 % · 格挡率 6～8 % · 生命 8～11 life<br>特效　生命掉到 35% 以下时化成水 2 秒：不受伤害，冲开身边的敌人并冰冷（冷却 30 秒）<br>标注来源　只从水魔王掉落<br>定向来源　boss_water_lord 专属 8%|
|[英魂狂斧](../data/items/uniques.json)<br>u_spirit_axe|武器 / 专属|底材　狂暴之斧 / axe_3<br>需求基准　45<br>原始区间　增强伤害 50～65 % · 攻击速度 10～14 % · 生命偷取 3～4 %<br>特效　击杀敌人后化成英魂 4 秒：攻击速度 +30%（再杀刷新时间）<br>标注来源　只从古代狂战士掉落<br>定向来源　boss_ancient_berserker 专属 8%|
|[献祭石颅](../data/items/uniques.json)<br>u_altar_skull|副手 / 专属|底材　亡语骨颅 / skull_3<br>需求基准　45<br>原始区间　召唤物伤害 14～18 % · 召唤物生命 10～14 % · 骷髅战士等级 1～2<br>特效　骷髅战士、骷髅弓手被打碎时化成石像，3 秒后站起来：大一倍、生命翻倍、伤害 +50%（每 4 秒最多一只）<br>标注来源　只从邪恶术士掉落<br>定向来源　boss_evil_warlock 专属 8%|
|[冰魔之爪](../data/items/uniques.json)<br>u_ice_claw|武器 / 专属|底材　巫妖魔杖 / wand_3<br>需求基准　45<br>原始区间　法术增强 18～24 % · 冰锥等级 1～2 · 冻住几率 10～14 %<br>特效　每第 5 个冰霜法术，天上砸下一根冰魔的冰柱砸向最近的敌人：一圈 2 倍法术伤害的冰冷伤害，冻住 1.5 秒<br>标注来源　只从冰魔掉落<br>定向来源　boss_ice_demon 专属 8%|
|[瘟疫之杖](../data/items/uniques.json)<br>u_plague_wand|武器 / 专属|底材　巫妖魔杖 / wand_3<br>需求基准　45<br>原始区间　法术增强 18～24 % · 骨灵等级 1～2 · 投射伤害 10～14 %<br>特效　每第 5 个骨系法术或尸爆，放出一颗瘟疫法师的骷髅绿球追最近的敌人：炸开一圈 2.5 倍法术伤害的毒素伤害<br>标注来源　只从瘟疫法师掉落<br>定向来源　boss_plague_mage 专属 8%|
|[堕王之冠](../data/items/uniques.json)<br>u_fallen_crown|头盔 / 专属|底材　暗影兜帽 / cap_3<br>需求基准　45<br>原始区间　怒气上限 18～24 · 击中获得怒气 3～4 · 技能消耗减免 8～10 %<br>特效　每花掉 100 点怒气，身边射出一圈保罗的白骨：穿过敌人，碰到的挨 2 倍武器伤害<br>标注来源　只从堕落的国王保罗掉落<br>定向来源　boss_fallen_king 专属 8%|

## 底材

|名称 / ID|分类|规则与参数|
|---|---|---|
|[短剑](../data/items/bases.json)<br>sword_1|武器 / normal|门槛　qlvl 1 · 最大孔数 2<br>标签　weapon、sword、one_hand<br>基础攻速　1.3<br>基础暴击　5%<br>关联特殊装备　虚影之刃、誓约之剑<br>物等 1　物理 (3.0, 8.0) · 法术 (1.0, 1.0)（公式样例）<br>物等 30　物理 (10.0, 27.0) · 法术 (1.0, 3.0)（公式样例）<br>物等 70　物理 (42.0, 113.0) · 法术 (5.0, 12.0)（公式样例）|
|[弯刀](../data/items/bases.json)<br>sword_2|武器 / exceptional|门槛　qlvl 30 · 最大孔数 2<br>标签　weapon、sword、one_hand<br>基础攻速　1.3<br>基础暴击　5%<br>物等 1　物理 (3.0, 9.0) · 法术 (1.0, 1.0)（公式样例）<br>物等 30　物理 (12.0, 30.0) · 法术 (1.0, 3.0)（公式样例）<br>物等 70　物理 (48.0, 123.0) · 法术 (5.0, 13.0)（公式样例）|
|[幻影之刃](../data/items/bases.json)<br>sword_3|武器 / elite|门槛　qlvl 45 · 最大孔数 2<br>标签　weapon、sword、one_hand<br>基础攻速　1.3<br>基础暴击　5%<br>物等 1　物理 (4.0, 10.0) · 法术 (1.0, 1.0)（公式样例）<br>物等 30　物理 (12.0, 33.0) · 法术 (1.0, 4.0)（公式样例）<br>物等 70　物理 (51.0, 135.0) · 法术 (6.0, 15.0)（公式样例）|
|[手斧](../data/items/bases.json)<br>axe_1|武器 / normal|门槛　qlvl 1 · 最大孔数 2<br>标签　weapon、axe、one_hand<br>基础攻速　1.15<br>基础暴击　10%<br>关联特殊装备　屠夫之刃、溺钩<br>物等 1　物理 (3.0, 10.0) · 法术 (1.0, 1.0)（公式样例）<br>物等 30　物理 (11.0, 32.0) · 法术 (1.0, 3.0)（公式样例）<br>物等 70　物理 (44.0, 132.0) · 法术 (4.0, 13.0)（公式样例）|
|[战斧](../data/items/bases.json)<br>axe_2|武器 / exceptional|门槛　qlvl 30 · 最大孔数 2<br>标签　weapon、axe、one_hand<br>基础攻速　1.15<br>基础暴击　10%<br>物等 1　物理 (4.0, 10.0) · 法术 (1.0, 1.0)（公式样例）<br>物等 30　物理 (12.0, 34.0) · 法术 (1.0, 3.0)（公式样例）<br>物等 70　物理 (50.0, 143.0) · 法术 (5.0, 14.0)（公式样例）|
|[狂暴之斧](../data/items/bases.json)<br>axe_3|武器 / elite|门槛　qlvl 45 · 最大孔数 2<br>标签　weapon、axe、one_hand<br>基础攻速　1.15<br>基础暴击　10%<br>关联特殊装备　瓦西里的斧、英魂狂斧<br>物等 1　物理 (4.0, 11.0) · 法术 (1.0, 1.0)（公式样例）<br>物等 30　物理 (13.0, 38.0) · 法术 (1.0, 4.0)（公式样例）<br>物等 70　物理 (54.0, 157.0) · 法术 (5.0, 15.0)（公式样例）|
|[钉锤](../data/items/bases.json)<br>mace_1|武器 / normal|门槛　qlvl 1 · 最大孔数 2<br>标签　weapon、mace、one_hand<br>基础攻速　1.0<br>基础暴击　5%<br>关联特殊装备　铁砧之锤<br>物等 1　物理 (4.0, 10.0) · 法术 (1.0, 1.0)（公式样例）<br>物等 30　物理 (14.0, 35.0) · 法术 (1.0, 3.0)（公式样例）<br>物等 70　物理 (58.0, 144.0) · 法术 (5.0, 12.0)（公式样例）|
|[战锤](../data/items/bases.json)<br>mace_2|武器 / exceptional|门槛　qlvl 30 · 最大孔数 2<br>标签　weapon、mace、one_hand<br>基础攻速　1.0<br>基础暴击　5%<br>关联特殊装备　盐婆的盐勺<br>物等 1　物理 (5.0, 11.0) · 法术 (1.0, 1.0)（公式样例）<br>物等 30　物理 (16.0, 38.0) · 法术 (1.0, 3.0)（公式样例）<br>物等 70　物理 (64.0, 158.0) · 法术 (5.0, 13.0)（公式样例）|
|[雷鸣之锤](../data/items/bases.json)<br>mace_3|武器 / elite|门槛　qlvl 45 · 最大孔数 2<br>标签　weapon、mace、one_hand<br>基础攻速　1.0<br>基础暴击　5%<br>物等 1　物理 (5.0, 13.0) · 法术 (1.0, 1.0)（公式样例）<br>物等 30　物理 (16.0, 42.0) · 法术 (1.0, 4.0)（公式样例）<br>物等 70　物理 (68.0, 174.0) · 法术 (6.0, 15.0)（公式样例）|
|[双手剑](../data/items/bases.json)<br>greatsword_1|武器 / normal|门槛　qlvl 3 · 最大孔数 3<br>标签　weapon、sword、two_hand<br>基础攻速　1.1<br>基础暴击　5%<br>物等 1　物理 (5.0, 11.0) · 法术 (1.0, 1.0)（公式样例）<br>物等 30　物理 (15.0, 38.0) · 法术 (1.0, 3.0)（公式样例）<br>物等 70　物理 (63.0, 157.0) · 法术 (6.0, 15.0)（公式样例）|
|[斩首剑](../data/items/bases.json)<br>greatsword_2|武器 / exceptional|门槛　qlvl 32 · 最大孔数 3<br>标签　weapon、sword、two_hand<br>基础攻速　1.1<br>基础暴击　5%<br>关联特殊装备　卫城长枪、城主的长剑<br>物等 1　物理 (5.0, 13.0) · 法术 (1.0, 1.0)（公式样例）<br>物等 30　物理 (16.0, 42.0) · 法术 (2.0, 4.0)（公式样例）<br>物等 70　物理 (68.0, 174.0) · 法术 (6.0, 16.0)（公式样例）|
|[巨神之剑](../data/items/bases.json)<br>greatsword_3|武器 / elite|门槛　qlvl 47 · 最大孔数 3<br>标签　weapon、sword、two_hand<br>基础攻速　1.1<br>基础暴击　5%<br>关联特殊装备　断锁者<br>物等 1　物理 (6.0, 14.0) · 法术 (1.0, 1.0)（公式样例）<br>物等 30　物理 (18.0, 45.0) · 法术 (2.0, 4.0)（公式样例）<br>物等 70　物理 (77.0, 188.0) · 法术 (7.0, 17.0)（公式样例）|
|[巨斧](../data/items/bases.json)<br>greataxe_1|武器 / normal|门槛　qlvl 3 · 最大孔数 3<br>标签　weapon、axe、two_hand<br>基础攻速　1.0<br>基础暴击　10%<br>关联特殊装备　灼喉巨斧<br>物等 1　物理 (5.0, 13.0) · 法术 (1.0, 1.0)（公式样例）<br>物等 30　物理 (16.0, 42.0) · 法术 (1.0, 4.0)（公式样例）<br>物等 70　物理 (66.0, 176.0) · 法术 (6.0, 15.0)（公式样例）|
|[斩月斧](../data/items/bases.json)<br>greataxe_2|武器 / exceptional|门槛　qlvl 32 · 最大孔数 3<br>标签　weapon、axe、two_hand<br>基础攻速　1.0<br>基础暴击　10%<br>关联特殊装备　熔岩之心<br>物等 1　物理 (5.0, 14.0) · 法术 (1.0, 1.0)（公式样例）<br>物等 30　物理 (17.0, 47.0) · 法术 (1.0, 4.0)（公式样例）<br>物等 70　物理 (72.0, 194.0) · 法术 (6.0, 16.0)（公式样例）|
|[毁灭之斧](../data/items/bases.json)<br>greataxe_3|武器 / elite|门槛　qlvl 47 · 最大孔数 3<br>标签　weapon、axe、two_hand<br>基础攻速　1.0<br>基础暴击　10%<br>物等 1　物理 (6.0, 15.0) · 法术 (1.0, 1.0)（公式样例）<br>物等 30　物理 (19.0, 51.0) · 法术 (2.0, 4.0)（公式样例）<br>物等 70　物理 (80.0, 211.0) · 法术 (7.0, 18.0)（公式样例）|
|[巨锤](../data/items/bases.json)<br>maul_1|武器 / normal|门槛　qlvl 3 · 最大孔数 3<br>标签　weapon、mace、two_hand<br>基础攻速　0.9<br>基础暴击　5%<br>关联特殊装备　碎骨者<br>物等 1　物理 (6.0, 14.0) · 法术 (1.0, 1.0)（公式样例）<br>物等 30　物理 (20.0, 45.0) · 法术 (2.0, 3.0)（公式样例）<br>物等 70　物理 (83.0, 186.0) · 法术 (6.0, 14.0)（公式样例）|
|[碎颅锤](../data/items/bases.json)<br>maul_2|武器 / exceptional|门槛　qlvl 32 · 最大孔数 3<br>标签　weapon、mace、two_hand<br>基础攻速　0.9<br>基础暴击　5%<br>物等 1　物理 (7.0, 15.0) · 法术 (1.0, 1.0)（公式样例）<br>物等 30　物理 (22.0, 49.0) · 法术 (2.0, 4.0)（公式样例）<br>物等 70　物理 (92.0, 204.0) · 法术 (7.0, 15.0)（公式样例）|
|[泰坦之锤](../data/items/bases.json)<br>maul_3|武器 / elite|门槛　qlvl 47 · 最大孔数 3<br>标签　weapon、mace、two_hand<br>基础攻速　0.9<br>基础暴击　5%<br>关联特殊装备　商队的秤砣<br>物等 1　物理 (7.0, 16.0) · 法术 (1.0, 1.0)（公式样例）<br>物等 30　物理 (24.0, 54.0) · 法术 (2.0, 4.0)（公式样例）<br>物等 70　物理 (100.0, 223.0) · 法术 (8.0, 17.0)（公式样例）|
|[短弓](../data/items/bases.json)<br>bow_1|武器 / normal|门槛　qlvl 3 · 最大孔数 3<br>标签　weapon、bow、two_hand<br>基础攻速　1.2<br>基础暴击　5%<br>物等 1　物理 (4.0, 10.0) · 法术 (1.0, 1.0)（公式样例）<br>物等 30　物理 (14.0, 34.0) · 法术 (1.0, 3.0)（公式样例）<br>物等 70　物理 (59.0, 143.0) · 法术 (6.0, 14.0)（公式样例）|
|[战弓](../data/items/bases.json)<br>bow_2|武器 / exceptional|门槛　qlvl 32 · 最大孔数 3<br>标签　weapon、bow、two_hand<br>基础攻速　1.2<br>基础暴击　5%<br>物等 1　物理 (5.0, 12.0) · 法术 (1.0, 1.0)（公式样例）<br>物等 30　物理 (15.0, 38.0) · 法术 (2.0, 4.0)（公式样例）<br>物等 70　物理 (63.0, 159.0) · 法术 (6.0, 16.0)（公式样例）|
|[黑鸦长弓](../data/items/bases.json)<br>bow_3|武器 / elite|门槛　qlvl 47 · 最大孔数 3<br>标签　weapon、bow、two_hand<br>基础攻速　1.2<br>基础暴击　5%<br>物等 1　物理 (5.0, 12.0) · 法术 (1.0, 1.0)（公式样例）<br>物等 30　物理 (17.0, 41.0) · 法术 (2.0, 4.0)（公式样例）<br>物等 70　物理 (71.0, 171.0) · 法术 (7.0, 17.0)（公式样例）|
|[木杖](../data/items/bases.json)<br>staff_1|武器 / normal|门槛　qlvl 3 · 最大孔数 3<br>标签　weapon、staff、two_hand、caster<br>基础攻速　1.0<br>基础暴击　5%<br>关联特殊装备　守陵人的权杖、三色法杖<br>物等 1　物理 (1.0, 3.0) · 法术 (3.0, 7.0)（公式样例）<br>物等 30　物理 (4.0, 11.0) · 法术 (9.0, 24.0)（公式样例）<br>物等 70　物理 (17.0, 44.0) · 法术 (38.0, 98.0)（公式样例）|
|[骨杖](../data/items/bases.json)<br>staff_2|武器 / exceptional|门槛　qlvl 32 · 最大孔数 3<br>标签　weapon、staff、two_hand、caster<br>基础攻速　1.0<br>基础暴击　5%<br>关联特殊装备　晚钟<br>物等 1　物理 (1.0, 3.0) · 法术 (3.0, 8.0)（公式样例）<br>物等 30　物理 (5.0, 11.0) · 法术 (10.0, 26.0)（公式样例）<br>物等 70　物理 (19.0, 48.0) · 法术 (43.0, 106.0)（公式样例）|
|[幽魂法杖](../data/items/bases.json)<br>staff_3|武器 / elite|门槛　qlvl 47 · 最大孔数 3<br>标签　weapon、staff、two_hand、caster<br>基础攻速　1.0<br>基础暴击　5%<br>物等 1　物理 (2.0, 4.0) · 法术 (3.0, 8.0)（公式样例）<br>物等 30　物理 (5.0, 13.0) · 法术 (11.0, 28.0)（公式样例）<br>物等 70　物理 (21.0, 52.0) · 法术 (46.0, 116.0)（公式样例）|
|[白蜡魔杖](../data/items/bases.json)<br>wand_1|武器 / normal|门槛　qlvl 1 · 最大孔数 2<br>标签　weapon、wand、one_hand、caster<br>基础攻速　1.2<br>基础暴击　5%<br>关联特殊装备　余烬魔杖、沉城骨杖<br>物等 1　物理 (1.0, 2.0) · 法术 (2.0, 6.0)（公式样例）<br>物等 30　物理 (3.0, 7.0) · 法术 (8.0, 19.0)（公式样例）<br>物等 70　物理 (12.0, 30.0) · 法术 (32.0, 81.0)（公式样例）|
|[骨制魔杖](../data/items/bases.json)<br>wand_2|武器 / exceptional|门槛　qlvl 30 · 最大孔数 2<br>标签　weapon、wand、one_hand、caster<br>基础攻速　1.2<br>基础暴击　5%<br>物等 1　物理 (1.0, 2.0) · 法术 (3.0, 6.0)（公式样例）<br>物等 30　物理 (3.0, 8.0) · 法术 (9.0, 21.0)（公式样例）<br>物等 70　物理 (13.0, 33.0) · 法术 (35.0, 89.0)（公式样例）|
|[巫妖魔杖](../data/items/bases.json)<br>wand_3|武器 / elite|门槛　qlvl 45 · 最大孔数 2<br>标签　weapon、wand、one_hand、caster<br>基础攻速　1.2<br>基础暴击　5%<br>关联特殊装备　狼道的火把、冰魔之爪、瘟疫之杖<br>物等 1　物理 (1.0, 3.0) · 法术 (3.0, 7.0)（公式样例）<br>物等 30　物理 (4.0, 8.0) · 法术 (10.0, 23.0)（公式样例）<br>物等 70　物理 (15.0, 35.0) · 法术 (41.0, 94.0)（公式样例）|
|[水晶球](../data/items/bases.json)<br>orb_1|副手 / normal|门槛　qlvl 1 · 最大孔数 1<br>标签　offhand、orb、caster<br>关联特殊装备　守墓人的冰灯、潮汐法球、千面之镜|
|[星辉法球](../data/items/bases.json)<br>orb_2|副手 / exceptional|门槛　qlvl 30 · 最大孔数 1<br>标签　offhand、orb、caster<br>关联特殊装备　盐晶法球|
|[永夜之眼](../data/items/bases.json)<br>orb_3|副手 / elite|门槛　qlvl 45 · 最大孔数 1<br>标签　offhand、orb、caster<br>关联特殊装备　门后之星、卡缅的钱袋、炎魔之心|
|[旧骨颅](../data/items/bases.json)<br>skull_1|副手 / normal|门槛　qlvl 1 · 最大孔数 1<br>标签　offhand、skull、caster<br>关联特殊装备　獠牙骨颅、腐血骨颅、灼骨颅|
|[刻纹骨颅](../data/items/bases.json)<br>skull_2|副手 / exceptional|门槛　qlvl 30 · 最大孔数 1<br>标签　offhand、skull、caster<br>关联特殊装备　腌过的骨颅|
|[亡语骨颅](../data/items/bases.json)<br>skull_3|副手 / elite|门槛　qlvl 45 · 最大孔数 1<br>标签　offhand、skull、caster<br>关联特殊装备　守门人的骨、守夜人的长明骨颅、被献者的名册、白喉的獠牙、献祭石颅|
|[小圆盾](../data/items/bases.json)<br>buckler_1|副手 / normal|门槛　qlvl 4 · 最大孔数 2<br>标签　armor_piece、offhand、shield<br>基础格挡　20%|
|[鳞盾](../data/items/bases.json)<br>buckler_2|副手 / exceptional|门槛　qlvl 33 · 最大孔数 2<br>标签　armor_piece、offhand、shield<br>基础格挡　20%|
|[符文圆盾](../data/items/bases.json)<br>buckler_3|副手 / elite|门槛　qlvl 48 · 最大孔数 2<br>标签　armor_piece、offhand、shield<br>基础格挡　20%|
|[大盾](../data/items/bases.json)<br>tower_1|副手 / normal|门槛　qlvl 4 · 最大孔数 2<br>标签　armor_piece、offhand、shield<br>基础格挡　28%<br>关联特殊装备　墓守之盾|
|[塔盾](../data/items/bases.json)<br>tower_2|副手 / exceptional|门槛　qlvl 33 · 最大孔数 2<br>标签　armor_piece、offhand、shield<br>基础格挡　28%<br>关联特殊装备　潮汐之盾|
|[圣堂巨盾](../data/items/bases.json)<br>tower_3|副手 / elite|门槛　qlvl 48 · 最大孔数 2<br>标签　armor_piece、offhand、shield<br>基础格挡　28%|
|[皮帽](../data/items/bases.json)<br>cap_1|头盔 / normal|门槛　qlvl 1 · 最大孔数 2<br>标签　armor_piece、helm<br>关联特殊装备　观星者的兜帽、余烬祭司的兜帽、送葬人的兜帽、剑舞者的头盔、守夜人的兜帽、亡军统帅的骨冠、炉主的冠冕|
|[战帽](../data/items/bases.json)<br>cap_2|头盔 / exceptional|门槛　qlvl 30 · 最大孔数 2<br>标签　armor_piece、helm|
|[暗影兜帽](../data/items/bases.json)<br>cap_3|头盔 / elite|门槛　qlvl 45 · 最大孔数 2<br>标签　armor_piece、helm<br>关联特殊装备　堕王之冠|
|[骨盔](../data/items/bases.json)<br>bonehelm_1|头盔 / normal|门槛　qlvl 4 · 最大孔数 2<br>标签　armor_piece、helm<br>关联特殊装备　骸骨王冠、无面者|
|[角盔](../data/items/bases.json)<br>bonehelm_2|头盔 / exceptional|门槛　qlvl 33 · 最大孔数 2<br>标签　armor_piece、helm<br>关联特殊装备　风暴之冠|
|[恶魔头盔](../data/items/bases.json)<br>bonehelm_3|头盔 / elite|门槛　qlvl 48 · 最大孔数 2<br>标签　armor_piece、helm<br>关联特殊装备　守锁人的血冠、战神之冠、霜鬃传承之冠|
|[皮甲](../data/items/bases.json)<br>leather_1|衣服 / normal|门槛　qlvl 4 · 最大孔数 3<br>标签　armor_piece、armor<br>关联特殊装备　观星者的长袍、余烬祭司的长袍、送葬人的长袍、骨语者的长袍、亡军统帅的战袍|
|[镶钉甲](../data/items/bases.json)<br>leather_2|衣服 / exceptional|门槛　qlvl 33 · 最大孔数 3<br>标签　armor_piece、armor<br>关联特殊装备　报潮人的蓝外套、账房先生的皮袄|
|[暗鳞甲](../data/items/bases.json)<br>leather_3|衣服 / elite|门槛　qlvl 48 · 最大孔数 3<br>标签　armor_piece、armor|
|[链甲](../data/items/bases.json)<br>chain_1|衣服 / normal|门槛　qlvl 4 · 最大孔数 3<br>标签　armor_piece、armor<br>关联特殊装备　铁砧之心、万骨长袍|
|[板甲](../data/items/bases.json)<br>chain_2|衣服 / exceptional|门槛　qlvl 33 · 最大孔数 3<br>标签　armor_piece、armor<br>关联特殊装备　风暴之铠|
|[圣甲](../data/items/bases.json)<br>chain_3|衣服 / elite|门槛　qlvl 48 · 最大孔数 3<br>标签　armor_piece、armor<br>关联特殊装备　守锁人的骨甲、狂战之心|
|[皮手套](../data/items/bases.json)<br>gloves_1|手套 / normal|门槛　qlvl 1 · 最大孔数 0<br>标签　armor_piece、gloves<br>关联特殊装备　观星者的手套、余烬祭司的手套、雷行者的手套、骨语者的手套、守夜人的手套、溃疮手套、风箱手套|
|[重手套](../data/items/bases.json)<br>gloves_2|手套 / exceptional|门槛　qlvl 30 · 最大孔数 0<br>标签　armor_piece、gloves|
|[吸血鬼之手](../data/items/bases.json)<br>gloves_3|手套 / elite|门槛　qlvl 45 · 最大孔数 0<br>标签　armor_piece、gloves|
|[链手套](../data/items/bases.json)<br>gauntlets_1|手套 / normal|门槛　qlvl 1 · 最大孔数 0<br>标签　armor_piece、gloves<br>关联特殊装备　剑舞者的护腕、闸工铁拳|
|[铁护手](../data/items/bases.json)<br>gauntlets_2|手套 / exceptional|门槛　qlvl 30 · 最大孔数 0<br>标签　armor_piece、gloves<br>关联特殊装备　不眠者护手、醉步护手|
|[巨人之握](../data/items/bases.json)<br>gauntlets_3|手套 / elite|门槛　qlvl 45 · 最大孔数 0<br>标签　armor_piece、gloves<br>关联特殊装备　守锁人的炉手、狼皮护手|
|[腰带](../data/items/bases.json)<br>sash_1|腰带 / normal|门槛　qlvl 1 · 最大孔数 0<br>标签　armor_piece、belt<br>关联特殊装备　雷行者的腰带、剑舞者的腰带、守夜人的腰绳、掘墓人的腰绳、喷火者腰带、拾荒者的口袋|
|[重腰带](../data/items/bases.json)<br>sash_2|腰带 / exceptional|门槛　qlvl 30 · 最大孔数 0<br>标签　armor_piece、belt|
|[魔皮腰带](../data/items/bases.json)<br>sash_3|腰带 / elite|门槛　qlvl 45 · 最大孔数 0<br>标签　armor_piece、belt<br>关联特殊装备　向导的背绳|
|[链腰带](../data/items/bases.json)<br>girdle_1|腰带 / normal|门槛　qlvl 1 · 最大孔数 0<br>标签　armor_piece、belt<br>关联特殊装备　腐血战带|
|[铁腰带](../data/items/bases.json)<br>girdle_2|腰带 / exceptional|门槛　qlvl 30 · 最大孔数 0<br>标签　armor_piece、belt<br>关联特殊装备　风暴之束|
|[战神腰带](../data/items/bases.json)<br>girdle_3|腰带 / elite|门槛　qlvl 45 · 最大孔数 0<br>标签　armor_piece、belt|
|[轻靴](../data/items/bases.json)<br>boots_1|鞋子 / normal|门槛　qlvl 1 · 最大孔数 0<br>标签　armor_piece、boots<br>关联特殊装备　雷行者的长靴、送葬人的布靴、剑舞者的软靴、流浪者的旧靴、骨语者的骨靴、亡军统帅的长靴、闸门之靴、旅人之靴|
|[重靴](../data/items/bases.json)<br>boots_2|鞋子 / exceptional|门槛　qlvl 30 · 最大孔数 0<br>标签　armor_piece、boots<br>关联特殊装备　风行者|
|[暗影之靴](../data/items/bases.json)<br>boots_3|鞋子 / elite|门槛　qlvl 45 · 最大孔数 0<br>标签　armor_piece、boots<br>关联特殊装备　翻山人的靴子|
|[链靴](../data/items/bases.json)<br>greaves_1|鞋子 / normal|门槛　qlvl 1 · 最大孔数 0<br>标签　armor_piece、boots|
|[铁靴](../data/items/bases.json)<br>greaves_2|鞋子 / exceptional|门槛　qlvl 30 · 最大孔数 0<br>标签　armor_piece、boots|
|[巨人之靴](../data/items/bases.json)<br>greaves_3|鞋子 / elite|门槛　qlvl 45 · 最大孔数 0<br>标签　armor_piece、boots<br>关联特殊装备　守锁人的门靴|
|[护身符](../data/items/bases.json)<br>amulet|项链 / normal|门槛　qlvl 1 · 最大孔数 0<br>标签　jewelry、amulet<br>关联特殊装备　观星者的星坠、送葬人的念珠、流浪者的护符、骨语者的骨笛、亡军统帅的兵符、贪婪之眼、血契念珠、坠火项链、邮差的铜铃、吉姆的矿灯、守门人的钟舌、导师的星盘、银誓念珠、老鲁的罗盘、向导的灯|
|[戒指](../data/items/bases.json)<br>ring|戒指 / normal|门槛　qlvl 1 · 最大孔数 0<br>标签　jewelry、ring<br>关联特殊装备　风暴之戒、余烬祭司的指环、雷行者的指环、流浪者的指环、守夜人的指环、血之女王的指环、溺亡弓手的指骨、深渊之戒、潮主的戒指|

## 词缀

|名称 / ID|分类|规则与参数|
|---|---|---|
|[粗糙的](../data/items/affixes.json)<br>phys_flat_t1|前缀 / T1|属性　物理伤害 2～4 hit<br>分组　phys_flat<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　weapon<br>职业　未指定 classes|
|[锐利的](../data/items/affixes.json)<br>phys_flat_t2|前缀 / T2|属性　物理伤害 3～6 hit<br>分组　phys_flat<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　weapon<br>职业　未指定 classes|
|[致命的](../data/items/affixes.json)<br>phys_flat_t3|前缀 / T3|属性　物理伤害 4～7 hit<br>分组　phys_flat<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　weapon<br>职业　未指定 classes|
|[破甲的](../data/items/affixes.json)<br>phys_flat_t4|前缀 / T4|属性　物理伤害 5～9 hit<br>分组　phys_flat<br>入池　物等 ≥ 50 · 权重 100<br>适用标签　weapon<br>职业　未指定 classes|
|[裂魂的](../data/items/affixes.json)<br>phys_flat_t5|前缀 / T5|属性　物理伤害 6～11 hit<br>分组　phys_flat<br>入池　物等 ≥ 62 · 权重 100 · 回响<br>适用标签　weapon<br>职业　未指定 classes|
|[灵光的](../data/items/affixes.json)<br>spell_flat_t1|前缀 / T1|属性　法术伤害 1～3 hit<br>分组　spell_flat<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　staff、wand<br>职业　元素法师、死灵法师|
|[咒力的](../data/items/affixes.json)<br>spell_flat_t2|前缀 / T2|属性　法术伤害 2～4 hit<br>分组　spell_flat<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　staff、wand<br>职业　元素法师、死灵法师|
|[秘焰的](../data/items/affixes.json)<br>spell_flat_t3|前缀 / T3|属性　法术伤害 3～5 hit<br>分组　spell_flat<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　staff、wand<br>职业　元素法师、死灵法师|
|[法潮的](../data/items/affixes.json)<br>spell_flat_t4|前缀 / T4|属性　法术伤害 4～7 hit<br>分组　spell_flat<br>入池　物等 ≥ 50 · 权重 100<br>适用标签　staff、wand<br>职业　元素法师、死灵法师|
|[神谕的](../data/items/affixes.json)<br>spell_flat_t5|前缀 / T5|属性　法术伤害 4～8 hit<br>分组　spell_flat<br>入池　物等 ≥ 62 · 权重 100 · 回响<br>适用标签　staff、wand<br>职业　元素法师、死灵法师|
|[锋利的](../data/items/affixes.json)<br>phys_pct_t1|前缀 / T1|属性　增强伤害 15～25 %<br>分组　phys_pct<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　weapon<br>职业　未指定 classes|
|[精良的](../data/items/affixes.json)<br>phys_pct_t2|前缀 / T2|属性　增强伤害 25～40 %<br>分组　phys_pct<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　weapon<br>职业　未指定 classes|
|[残暴的](../data/items/affixes.json)<br>phys_pct_t3|前缀 / T3|属性　增强伤害 35～55 %<br>分组　phys_pct<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　weapon<br>职业　未指定 classes|
|[屠戮的](../data/items/affixes.json)<br>phys_pct_t4|前缀 / T4|属性　增强伤害 45～65 %<br>分组　phys_pct<br>入池　物等 ≥ 50 · 权重 100<br>适用标签　weapon<br>职业　未指定 classes|
|[神匠的](../data/items/affixes.json)<br>phys_pct_t5|前缀 / T5|属性　增强伤害 55～80 %<br>分组　phys_pct<br>入池　物等 ≥ 62 · 权重 100 · 回响<br>适用标签　weapon<br>职业　未指定 classes|
|[炽热的](../data/items/affixes.json)<br>fire_dmg_t1|前缀 / T1|属性　火焰伤害 1～3 hit<br>分组　fire_dmg<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　weapon、ring、amulet<br>职业　狂战士、merc|
|[燃烧的](../data/items/affixes.json)<br>fire_dmg_t2|前缀 / T2|属性　火焰伤害 2～4 hit<br>分组　fire_dmg<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　weapon、ring、amulet<br>职业　狂战士、merc|
|[熔岩的](../data/items/affixes.json)<br>fire_dmg_t3|前缀 / T3|属性　火焰伤害 2～5 hit<br>分组　fire_dmg<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　weapon、ring、amulet<br>职业　狂战士、merc|
|[焚天的](../data/items/affixes.json)<br>fire_dmg_t4|前缀 / T4|属性　火焰伤害 3～7 hit<br>分组　fire_dmg<br>入池　物等 ≥ 50 · 权重 100<br>适用标签　weapon、ring、amulet<br>职业　狂战士、merc|
|[炎魔的](../data/items/affixes.json)<br>fire_dmg_t5|前缀 / T5|属性　火焰伤害 3～7 hit<br>分组　fire_dmg<br>入池　物等 ≥ 62 · 权重 100 · 回响<br>适用标签　weapon、ring、amulet<br>职业　狂战士、merc|
|[寒冷的](../data/items/affixes.json)<br>cold_dmg_t1|前缀 / T1|属性　冰冷伤害 1～3 hit<br>分组　cold_dmg<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　weapon、ring、amulet<br>职业　狂战士、merc|
|[冰霜的](../data/items/affixes.json)<br>cold_dmg_t2|前缀 / T2|属性　冰冷伤害 2～4 hit<br>分组　cold_dmg<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　weapon、ring、amulet<br>职业　狂战士、merc|
|[冰川的](../data/items/affixes.json)<br>cold_dmg_t3|前缀 / T3|属性　冰冷伤害 2～5 hit<br>分组　cold_dmg<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　weapon、ring、amulet<br>职业　狂战士、merc|
|[极寒的](../data/items/affixes.json)<br>cold_dmg_t4|前缀 / T4|属性　冰冷伤害 3～7 hit<br>分组　cold_dmg<br>入池　物等 ≥ 50 · 权重 100<br>适用标签　weapon、ring、amulet<br>职业　狂战士、merc|
|[永冻的](../data/items/affixes.json)<br>cold_dmg_t5|前缀 / T5|属性　冰冷伤害 3～7 hit<br>分组　cold_dmg<br>入池　物等 ≥ 62 · 权重 100 · 回响<br>适用标签　weapon、ring、amulet<br>职业　狂战士、merc|
|[闪电的](../data/items/affixes.json)<br>light_dmg_t1|前缀 / T1|属性　闪电伤害 1～4 hit<br>分组　light_dmg<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　weapon、ring、amulet<br>职业　狂战士、merc|
|[雷鸣的](../data/items/affixes.json)<br>light_dmg_t2|前缀 / T2|属性　闪电伤害 1～6 hit<br>分组　light_dmg<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　weapon、ring、amulet<br>职业　狂战士、merc|
|[风暴的](../data/items/affixes.json)<br>light_dmg_t3|前缀 / T3|属性　闪电伤害 1～7 hit<br>分组　light_dmg<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　weapon、ring、amulet<br>职业　狂战士、merc|
|[霹雳的](../data/items/affixes.json)<br>light_dmg_t4|前缀 / T4|属性　闪电伤害 2～9 hit<br>分组　light_dmg<br>入池　物等 ≥ 50 · 权重 100<br>适用标签　weapon、ring、amulet<br>职业　狂战士、merc|
|[天雷的](../data/items/affixes.json)<br>light_dmg_t5|前缀 / T5|属性　闪电伤害 2～10 hit<br>分组　light_dmg<br>入池　物等 ≥ 62 · 权重 100 · 回响<br>适用标签　weapon、ring、amulet<br>职业　狂战士、merc|
|[腐蚀的](../data/items/affixes.json)<br>poison_dmg_t1|前缀 / T1|属性　毒素伤害 3～8 hit<br>分组　poison_dmg<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　weapon、ring、amulet<br>职业　狂战士、merc|
|[剧毒的](../data/items/affixes.json)<br>poison_dmg_t2|前缀 / T2|属性　毒素伤害 5～12 hit<br>分组　poison_dmg<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　weapon、ring、amulet<br>职业　狂战士、merc|
|[瘟疫的](../data/items/affixes.json)<br>poison_dmg_t3|前缀 / T3|属性　毒素伤害 6～15 hit<br>分组　poison_dmg<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　weapon、ring、amulet<br>职业　狂战士、merc|
|[枯萎的](../data/items/affixes.json)<br>poison_dmg_t4|前缀 / T4|属性　毒素伤害 8～20 hit<br>分组　poison_dmg<br>入池　物等 ≥ 50 · 权重 100<br>适用标签　weapon、ring、amulet<br>职业　狂战士、merc|
|[死疫的](../data/items/affixes.json)<br>poison_dmg_t5|前缀 / T5|属性　毒素伤害 9～21 hit<br>分组　poison_dmg<br>入池　物等 ≥ 62 · 权重 100 · 回响<br>适用标签　weapon、ring、amulet<br>职业　狂战士、merc|
|[坚固的](../data/items/affixes.json)<br>armor_flat_t1|前缀 / T1|属性　护甲 3～6 armor<br>分组　armor_flat<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　helm、armor、gloves、belt、boots、shield<br>职业　未指定 classes|
|[加固的](../data/items/affixes.json)<br>armor_flat_t2|前缀 / T2|属性　护甲 3～7 armor<br>分组　armor_flat<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　helm、armor、gloves、belt、boots、shield<br>职业　未指定 classes|
|[坚不可摧的](../data/items/affixes.json)<br>armor_flat_t3|前缀 / T3|属性　护甲 3～8 armor<br>分组　armor_flat<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　helm、armor、gloves、belt、boots、shield<br>职业　未指定 classes|
|[磐石的](../data/items/affixes.json)<br>armor_flat_t4|前缀 / T4|属性　护甲 4～9 armor<br>分组　armor_flat<br>入池　物等 ≥ 50 · 权重 100<br>适用标签　helm、armor、gloves、belt、boots、shield<br>职业　未指定 classes|
|[山岳的](../data/items/affixes.json)<br>armor_flat_t5|前缀 / T5|属性　护甲 4～11 armor<br>分组　armor_flat<br>入池　物等 ≥ 62 · 权重 100 · 回响<br>适用标签　helm、armor、gloves、belt、boots、shield<br>职业　未指定 classes|
|[硬化的](../data/items/affixes.json)<br>armor_pct_t1|前缀 / T1|属性　增强防御 10～20 %<br>分组　armor_pct<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　helm、armor、gloves、belt、boots、shield<br>职业　未指定 classes|
|[铁质的](../data/items/affixes.json)<br>armor_pct_t2|前缀 / T2|属性　增强防御 10～25 %<br>分组　armor_pct<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　helm、armor、gloves、belt、boots、shield<br>职业　未指定 classes|
|[钢铁的](../data/items/affixes.json)<br>armor_pct_t3|前缀 / T3|属性　增强防御 10～30 %<br>分组　armor_pct<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　helm、armor、gloves、belt、boots、shield<br>职业　未指定 classes|
|[精钢的](../data/items/affixes.json)<br>armor_pct_t4|前缀 / T4|属性　增强防御 12～32 %<br>分组　armor_pct<br>入池　物等 ≥ 50 · 权重 100<br>适用标签　helm、armor、gloves、belt、boots、shield<br>职业　未指定 classes|
|[秘银的](../data/items/affixes.json)<br>armor_pct_t5|前缀 / T5|属性　增强防御 12～40 %<br>分组　armor_pct<br>入池　物等 ≥ 62 · 权重 100 · 回响<br>适用标签　helm、armor、gloves、belt、boots、shield<br>职业　未指定 classes|
|[强健的](../data/items/affixes.json)<br>life_max_t1|前缀 / T1|属性　生命 5～8 life<br>分组　life_max<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　helm、armor、gloves、belt、boots、shield、amulet、ring<br>职业　未指定 classes|
|[茁壮的](../data/items/affixes.json)<br>life_max_t2|前缀 / T2|属性　生命 5～9 life<br>分组　life_max<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　helm、armor、gloves、belt、boots、shield、amulet、ring<br>职业　未指定 classes|
|[巨人的](../data/items/affixes.json)<br>life_max_t3|前缀 / T3|属性　生命 5～10 life<br>分组　life_max<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　helm、armor、gloves、belt、boots、shield、amulet、ring<br>职业　未指定 classes|
|[泰坦的](../data/items/affixes.json)<br>life_max_t4|前缀 / T4|属性　生命 5～11 life<br>分组　life_max<br>入池　物等 ≥ 50 · 权重 100<br>适用标签　helm、armor、gloves、belt、boots、shield、amulet、ring<br>职业　未指定 classes|
|[神祇的](../data/items/affixes.json)<br>life_max_t5|前缀 / T5|属性　生命 5～12 life<br>分组　life_max<br>入池　物等 ≥ 62 · 权重 100 · 回响<br>适用标签　helm、armor、gloves、belt、boots、shield、amulet、ring<br>职业　未指定 classes|
|[愤怒的](../data/items/affixes.json)<br>resource_max_t1|前缀 / T1|属性　怒气上限 3～6<br>分组　resource_max<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　helm、amulet、ring<br>职业　未指定 classes|
|[狂怒的](../data/items/affixes.json)<br>resource_max_t2|前缀 / T2|属性　怒气上限 7～12<br>分组　resource_max<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　helm、amulet、ring<br>职业　未指定 classes|
|[暴怒的](../data/items/affixes.json)<br>resource_max_t3|前缀 / T3|属性　怒气上限 13～20<br>分组　resource_max<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　helm、amulet、ring<br>职业　未指定 classes|
|[狂暴的](../data/items/affixes.json)<br>resource_max_t4|前缀 / T4|属性　怒气上限 18～26<br>分组　resource_max<br>入池　物等 ≥ 50 · 权重 100<br>适用标签　helm、amulet、ring<br>职业　狂战士|
|[焚怒的](../data/items/affixes.json)<br>resource_max_t5|前缀 / T5|属性　怒气上限 24～32<br>分组　resource_max<br>入池　物等 ≥ 62 · 权重 100 · 回响<br>适用标签　helm、amulet、ring<br>职业　狂战士|
|[狂战士的](../data/items/affixes.json)<br>all_skills_t3|前缀 / T3|属性　全部技能 1<br>分组　all_skills<br>入池　物等 ≥ 35 · 权重 10<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[重击的](../data/items/affixes.json)<br>skill_bash_t1|前缀 / T1|属性　架势重击等级 1<br>分组　skill_bash<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[粉碎的](../data/items/affixes.json)<br>skill_bash_t2|前缀 / T2|属性　架势重击等级 1～2<br>分组　skill_bash<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[跳跃的](../data/items/affixes.json)<br>skill_leap_t1|前缀 / T1|属性　跳斩等级 1<br>分组　skill_leap<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[飞跃的](../data/items/affixes.json)<br>skill_leap_t2|前缀 / T2|属性　跳斩等级 1～2<br>分组　skill_leap<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[呐喊的](../data/items/affixes.json)<br>skill_warcry_t1|前缀 / T1|属性　战吼等级 1<br>分组　skill_warcry<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[咆哮的](../data/items/affixes.json)<br>skill_warcry_t2|前缀 / T2|属性　战吼等级 1～2<br>分组　skill_warcry<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[裂地的](../data/items/affixes.json)<br>skill_slam_t1|前缀 / T1|属性　地裂等级 1<br>分组　skill_slam<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[崩山的](../data/items/affixes.json)<br>skill_slam_t2|前缀 / T2|属性　地裂等级 1～2<br>分组　skill_slam<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[旋风的](../data/items/affixes.json)<br>skill_whirl_t1|前缀 / T1|属性　旋风斩等级 1<br>分组　skill_whirl<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[飓风的](../data/items/affixes.json)<br>skill_whirl_t2|前缀 / T2|属性　旋风斩等级 1～2<br>分组　skill_whirl<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[狂乱的](../data/items/affixes.json)<br>skill_frenzy_t1|前缀 / T1|属性　狂乱等级 1<br>分组　skill_frenzy<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[癫狂的](../data/items/affixes.json)<br>skill_frenzy_t2|前缀 / T2|属性　狂乱等级 1～2<br>分组　skill_frenzy<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[锁链的](../data/items/affixes.json)<br>skill_chain_axe_t1|前缀 / T1|属性　链斧等级 1<br>分组　skill_chain_axe<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[铁索的](../data/items/affixes.json)<br>skill_chain_axe_t2|前缀 / T2|属性　链斧等级 1～2<br>分组　skill_chain_axe<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[处刑的](../data/items/affixes.json)<br>skill_execute_t1|前缀 / T1|属性　处决等级 1<br>分组　skill_execute<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[斩首的](../data/items/affixes.json)<br>skill_execute_t2|前缀 / T2|属性　处决等级 1～2<br>分组　skill_execute<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[怒斩的](../data/items/affixes.json)<br>skill_fury_t1|前缀 / T1|属性　怒斩等级 1<br>分组　skill_fury<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[劈山的](../data/items/affixes.json)<br>skill_fury_t2|前缀 / T2|属性　怒斩等级 1～2<br>分组　skill_fury<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[挑衅的](../data/items/affixes.json)<br>skill_howl_t1|前缀 / T1|属性　挑衅等级 1<br>分组　skill_howl<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[激怒的](../data/items/affixes.json)<br>skill_howl_t2|前缀 / T2|属性　挑衅等级 1～2<br>分组　skill_howl<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[震吼的](../data/items/affixes.json)<br>skill_war_shout_t1|前缀 / T1|属性　震吼等级 1<br>分组　skill_war_shout<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[雷吼的](../data/items/affixes.json)<br>skill_war_shout_t2|前缀 / T2|属性　震吼等级 1～2<br>分组　skill_war_shout<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[搜刮的](../data/items/affixes.json)<br>skill_scavenge_t1|前缀 / T1|属性　搜刮等级 1<br>分组　skill_scavenge<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[掠夺的](../data/items/affixes.json)<br>skill_scavenge_t2|前缀 / T2|属性　搜刮等级 1～2<br>分组　skill_scavenge<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[剑士的](../data/items/affixes.json)<br>skill_m_sword_t1|前缀 / T1|属性　剑专精等级 1<br>分组　skill_m_sword<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[剑圣的](../data/items/affixes.json)<br>skill_m_sword_t2|前缀 / T2|属性　剑专精等级 1～2<br>分组　skill_m_sword<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[斧手的](../data/items/affixes.json)<br>skill_m_axe_t1|前缀 / T1|属性　斧专精等级 1<br>分组　skill_m_axe<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[斧王的](../data/items/affixes.json)<br>skill_m_axe_t2|前缀 / T2|属性　斧专精等级 1～2<br>分组　skill_m_axe<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[锤手的](../data/items/affixes.json)<br>skill_m_mace_t1|前缀 / T1|属性　锤专精等级 1<br>分组　skill_m_mace<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[锤王的](../data/items/affixes.json)<br>skill_m_mace_t2|前缀 / T2|属性　锤专精等级 1～2<br>分组　skill_m_mace<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[吃痛的](../data/items/affixes.json)<br>skill_pain_rage_t1|前缀 / T1|属性　痛怒等级 1<br>分组　skill_pain_rage<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[受难的](../data/items/affixes.json)<br>skill_pain_rage_t2|前缀 / T2|属性　痛怒等级 1～2<br>分组　skill_pain_rage<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[嗜血的](../data/items/affixes.json)<br>skill_blood_rage_t1|前缀 / T1|属性　血怒等级 1<br>分组　skill_blood_rage<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[血怒的](../data/items/affixes.json)<br>skill_blood_rage_t2|前缀 / T2|属性　血怒等级 1～2<br>分组　skill_blood_rage<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[不倒的](../data/items/affixes.json)<br>skill_unbroken_t1|前缀 / T1|属性　不倒等级 1<br>分组　skill_unbroken<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[不灭的](../data/items/affixes.json)<br>skill_unbroken_t2|前缀 / T2|属性　不倒等级 1～2<br>分组　skill_unbroken<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[铁骨的](../data/items/affixes.json)<br>skill_iron_bone_t1|前缀 / T1|属性　铁骨等级 1<br>分组　skill_iron_bone<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[钢骨的](../data/items/affixes.json)<br>skill_iron_bone_t2|前缀 / T2|属性　铁骨等级 1～2<br>分组　skill_iron_bone<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、helm、amulet<br>职业　未指定 classes|
|[之迅捷](../data/items/affixes.json)<br>atk_speed_t1|后缀 / T1|属性　攻击速度 4～8 %<br>分组　atk_speed<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　weapon、gloves<br>职业　未指定 classes|
|[之疾速](../data/items/affixes.json)<br>atk_speed_t2|后缀 / T2|属性　攻击速度 6～10 %<br>分组　atk_speed<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　weapon、gloves<br>职业　未指定 classes|
|[之狂热](../data/items/affixes.json)<br>atk_speed_t3|后缀 / T3|属性　攻击速度 8～12 %<br>分组　atk_speed<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　weapon、gloves<br>职业　未指定 classes|
|[之激昂](../data/items/affixes.json)<br>atk_speed_t4|后缀 / T4|属性　攻击速度 10～15 %<br>分组　atk_speed<br>入池　物等 ≥ 50 · 权重 100<br>适用标签　weapon、gloves<br>职业　未指定 classes|
|[之癫狂](../data/items/affixes.json)<br>atk_speed_t5|后缀 / T5|属性　攻击速度 12～16 %<br>分组　atk_speed<br>入池　物等 ≥ 62 · 权重 100 · 回响<br>适用标签　weapon、gloves<br>职业　未指定 classes|
|[之精准](../data/items/affixes.json)<br>crit_chance_t1|后缀 / T1|属性　暴击率 1～2 %<br>分组　crit_chance<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　weapon、gloves、ring、amulet、helm<br>职业　未指定 classes|
|[之锐眼](../data/items/affixes.json)<br>crit_chance_t2|后缀 / T2|属性　暴击率 2～3 %<br>分组　crit_chance<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　weapon、gloves、ring、amulet、helm<br>职业　未指定 classes|
|[之必杀](../data/items/affixes.json)<br>crit_chance_t3|后缀 / T3|属性　暴击率 2～4 %<br>分组　crit_chance<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　weapon、gloves、ring、amulet、helm<br>职业　未指定 classes|
|[之鹰眼](../data/items/affixes.json)<br>crit_chance_t4|后缀 / T4|属性　暴击率 3～6 %<br>分组　crit_chance<br>入池　物等 ≥ 50 · 权重 100<br>适用标签　weapon、gloves、ring、amulet、helm<br>职业　未指定 classes|
|[之死神](../data/items/affixes.json)<br>crit_chance_t5|后缀 / T5|属性　暴击率 4～7 %<br>分组　crit_chance<br>入池　物等 ≥ 62 · 权重 100 · 回响<br>适用标签　weapon、gloves、ring、amulet、helm<br>职业　未指定 classes|
|[之残忍](../data/items/affixes.json)<br>crit_dmg_t1|后缀 / T1|属性　暴击伤害 8～15 %<br>分组　crit_dmg<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　weapon、amulet、belt<br>职业　未指定 classes|
|[之屠戮](../data/items/affixes.json)<br>crit_dmg_t2|后缀 / T2|属性　暴击伤害 12～20 %<br>分组　crit_dmg<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　weapon、amulet、belt<br>职业　未指定 classes|
|[之毁灭](../data/items/affixes.json)<br>crit_dmg_t3|后缀 / T3|属性　暴击伤害 15～25 %<br>分组　crit_dmg<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　weapon、amulet、belt<br>职业　未指定 classes|
|[之碎骨](../data/items/affixes.json)<br>crit_dmg_t4|后缀 / T4|属性　暴击伤害 20～30 %<br>分组　crit_dmg<br>入池　物等 ≥ 50 · 权重 100<br>适用标签　weapon、amulet、belt<br>职业　未指定 classes|
|[之灭绝](../data/items/affixes.json)<br>crit_dmg_t5|后缀 / T5|属性　暴击伤害 25～40 %<br>分组　crit_dmg<br>入池　物等 ≥ 62 · 权重 100 · 回响<br>适用标签　weapon、amulet、belt<br>职业　未指定 classes|
|[之水蛭](../data/items/affixes.json)<br>life_steal_t1|后缀 / T1|属性　生命偷取 2～3 %<br>分组　life_steal<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　weapon、gloves、ring<br>职业　未指定 classes|
|[之吸血鬼](../data/items/affixes.json)<br>life_steal_t2|后缀 / T2|属性　生命偷取 4～5 %<br>分组　life_steal<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　weapon、gloves、ring<br>职业　未指定 classes|
|[之饮血者](../data/items/affixes.json)<br>life_steal_t3|后缀 / T3|属性　生命偷取 6～8 %<br>分组　life_steal<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　weapon、gloves、ring<br>职业　未指定 classes|
|[之怒火](../data/items/affixes.json)<br>resource_on_hit_t1|后缀 / T1|属性　击中获得怒气 1<br>分组　resource_on_hit<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　weapon、gloves、ring<br>职业　未指定 classes|
|[之狂怒](../data/items/affixes.json)<br>resource_on_hit_t2|后缀 / T2|属性　击中获得怒气 2<br>分组　resource_on_hit<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　weapon、gloves、ring<br>职业　未指定 classes|
|[之暴烈](../data/items/affixes.json)<br>resource_on_hit_t3|后缀 / T3|属性　击中获得怒气 3～4<br>分组　resource_on_hit<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　weapon、gloves、ring<br>职业　未指定 classes|
|[之怒涛](../data/items/affixes.json)<br>resource_on_hit_t4|后缀 / T4|属性　击中获得怒气 4～5<br>分组　resource_on_hit<br>入池　物等 ≥ 50 · 权重 100<br>适用标签　weapon、gloves、ring<br>职业　狂战士|
|[之焚怒](../data/items/affixes.json)<br>resource_on_hit_t5|后缀 / T5|属性　击中获得怒气 5～6<br>分组　resource_on_hit<br>入池　物等 ≥ 62 · 权重 100 · 回响<br>适用标签　weapon、gloves、ring<br>职业　狂战士|
|[之再生](../data/items/affixes.json)<br>life_regen_t1|后缀 / T1|属性　生命回复 0.3～0.6 life<br>分组　life_regen<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　armor、belt、ring<br>职业　未指定 classes|
|[之复苏](../data/items/affixes.json)<br>life_regen_t2|后缀 / T2|属性　生命回复 0.4～0.8 life<br>分组　life_regen<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　armor、belt、ring<br>职业　未指定 classes|
|[之不朽](../data/items/affixes.json)<br>life_regen_t3|后缀 / T3|属性　生命回复 0.5～1 life<br>分组　life_regen<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　armor、belt、ring<br>职业　未指定 classes|
|[之长生](../data/items/affixes.json)<br>life_regen_t4|后缀 / T4|属性　生命回复 0.6～1.2 life<br>分组　life_regen<br>入池　物等 ≥ 50 · 权重 100<br>适用标签　armor、belt、ring<br>职业　未指定 classes|
|[之涅槃](../data/items/affixes.json)<br>life_regen_t5|后缀 / T5|属性　生命回复 0.7～1.4 life<br>分组　life_regen<br>入池　物等 ≥ 62 · 权重 100 · 回响<br>适用标签　armor、belt、ring<br>职业　未指定 classes|
|[之专注](../data/items/affixes.json)<br>resource_regen_t1|后缀 / T1|属性　怒气回复 1<br>分组　resource_regen<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　helm、amulet、ring<br>职业　未指定 classes|
|[之意志](../data/items/affixes.json)<br>resource_regen_t2|后缀 / T2|属性　怒气回复 2<br>分组　resource_regen<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　helm、amulet、ring<br>职业　未指定 classes|
|[之战意](../data/items/affixes.json)<br>resource_regen_t3|后缀 / T3|属性　怒气回复 3～4<br>分组　resource_regen<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　helm、amulet、ring<br>职业　未指定 classes|
|[之战魂](../data/items/affixes.json)<br>resource_regen_t4|后缀 / T4|属性　怒气回复 4～5<br>分组　resource_regen<br>入池　物等 ≥ 50 · 权重 100<br>适用标签　helm、amulet、ring<br>职业　狂战士|
|[之不屈](../data/items/affixes.json)<br>resource_regen_t5|后缀 / T5|属性　怒气回复 5～6<br>分组　resource_regen<br>入池　物等 ≥ 62 · 权重 100 · 回响<br>适用标签　helm、amulet、ring<br>职业　狂战士|
|[之节制](../data/items/affixes.json)<br>cost_reduction_t1|后缀 / T1|属性　技能消耗减免 3～5 %<br>分组　cost_reduction<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　helm、gloves、amulet<br>职业　未指定 classes|
|[之从容](../data/items/affixes.json)<br>cost_reduction_t2|后缀 / T2|属性　技能消耗减免 6～8 %<br>分组　cost_reduction<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　helm、gloves、amulet<br>职业　未指定 classes|
|[之大师](../data/items/affixes.json)<br>cost_reduction_t3|后缀 / T3|属性　技能消耗减免 9～12 %<br>分组　cost_reduction<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　helm、gloves、amulet<br>职业　未指定 classes|
|[之防火](../data/items/affixes.json)<br>res_fire_t1|后缀 / T1|属性　火焰抗性 5～10 %<br>分组　res_fire<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　helm、armor、gloves、belt、boots、shield、amulet、ring<br>职业　未指定 classes|
|[之抗焰](../data/items/affixes.json)<br>res_fire_t2|后缀 / T2|属性　火焰抗性 11～20 %<br>分组　res_fire<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　helm、armor、gloves、belt、boots、shield、amulet、ring<br>职业　未指定 classes|
|[之炎魔](../data/items/affixes.json)<br>res_fire_t3|后缀 / T3|属性　火焰抗性 21～30 %<br>分组　res_fire<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　helm、armor、gloves、belt、boots、shield、amulet、ring<br>职业　未指定 classes|
|[之御寒](../data/items/affixes.json)<br>res_cold_t1|后缀 / T1|属性　冰冷抗性 5～10 %<br>分组　res_cold<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　helm、armor、gloves、belt、boots、shield、amulet、ring<br>职业　未指定 classes|
|[之抗冻](../data/items/affixes.json)<br>res_cold_t2|后缀 / T2|属性　冰冷抗性 11～20 %<br>分组　res_cold<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　helm、armor、gloves、belt、boots、shield、amulet、ring<br>职业　未指定 classes|
|[之冰原](../data/items/affixes.json)<br>res_cold_t3|后缀 / T3|属性　冰冷抗性 21～30 %<br>分组　res_cold<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　helm、armor、gloves、belt、boots、shield、amulet、ring<br>职业　未指定 classes|
|[之绝缘](../data/items/affixes.json)<br>res_light_t1|后缀 / T1|属性　闪电抗性 5～10 %<br>分组　res_light<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　helm、armor、gloves、belt、boots、shield、amulet、ring<br>职业　未指定 classes|
|[之避雷](../data/items/affixes.json)<br>res_light_t2|后缀 / T2|属性　闪电抗性 11～20 %<br>分组　res_light<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　helm、armor、gloves、belt、boots、shield、amulet、ring<br>职业　未指定 classes|
|[之雷神](../data/items/affixes.json)<br>res_light_t3|后缀 / T3|属性　闪电抗性 21～30 %<br>分组　res_light<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　helm、armor、gloves、belt、boots、shield、amulet、ring<br>职业　未指定 classes|
|[之解毒](../data/items/affixes.json)<br>res_poison_t1|后缀 / T1|属性　毒素抗性 5～10 %<br>分组　res_poison<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　helm、armor、gloves、belt、boots、shield、amulet、ring<br>职业　未指定 classes|
|[之净化](../data/items/affixes.json)<br>res_poison_t2|后缀 / T2|属性　毒素抗性 11～20 %<br>分组　res_poison<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　helm、armor、gloves、belt、boots、shield、amulet、ring<br>职业　未指定 classes|
|[之不腐](../data/items/affixes.json)<br>res_poison_t3|后缀 / T3|属性　毒素抗性 21～30 %<br>分组　res_poison<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　helm、armor、gloves、belt、boots、shield、amulet、ring<br>职业　未指定 classes|
|[之守护](../data/items/affixes.json)<br>res_all_t2|后缀 / T2|属性　全抗性 5～8 %<br>分组　res_all<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　shield、amulet<br>职业　未指定 classes|
|[之庇护](../data/items/affixes.json)<br>res_all_t3|后缀 / T3|属性　全抗性 9～15 %<br>分组　res_all<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　shield、amulet<br>职业　未指定 classes|
|[之格挡](../data/items/affixes.json)<br>block_t1|后缀 / T1|属性　格挡率 2～4 %<br>分组　block<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　shield<br>职业　未指定 classes|
|[之壁垒](../data/items/affixes.json)<br>block_t2|后缀 / T2|属性　格挡率 2～5 %<br>分组　block<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　shield<br>职业　未指定 classes|
|[之城墙](../data/items/affixes.json)<br>block_t3|后缀 / T3|属性　格挡率 3～6 %<br>分组　block<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　shield<br>职业　未指定 classes|
|[之要塞](../data/items/affixes.json)<br>block_t4|后缀 / T4|属性　格挡率 3～7 %<br>分组　block<br>入池　物等 ≥ 50 · 权重 100<br>适用标签　shield<br>职业　未指定 classes|
|[之不破](../data/items/affixes.json)<br>block_t5|后缀 / T5|属性　格挡率 3～9 %<br>分组　block<br>入池　物等 ≥ 62 · 权重 100 · 回响<br>适用标签　shield<br>职业　未指定 classes|
|[之旅人](../data/items/affixes.json)<br>move_speed_t1|后缀 / T1|属性　移动速度 5～10 %<br>分组　move_speed<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　boots<br>职业　未指定 classes|
|[之疾行](../data/items/affixes.json)<br>move_speed_t2|后缀 / T2|属性　移动速度 11～15 %<br>分组　move_speed<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　boots<br>职业　未指定 classes|
|[之风行](../data/items/affixes.json)<br>move_speed_t3|后缀 / T3|属性　移动速度 16～20 %<br>分组　move_speed<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　boots<br>职业　未指定 classes|
|[之幸运](../data/items/affixes.json)<br>magic_find_t1|后缀 / T1|属性　寻宝 5～10 %<br>分组　magic_find<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　helm、boots、amulet、ring<br>职业　未指定 classes|
|[之财富](../data/items/affixes.json)<br>magic_find_t2|后缀 / T2|属性　寻宝 11～20 %<br>分组　magic_find<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　helm、boots、amulet、ring<br>职业　未指定 classes|
|[之命运](../data/items/affixes.json)<br>magic_find_t3|后缀 / T3|属性　寻宝 21～30 %<br>分组　magic_find<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　helm、boots、amulet、ring<br>职业　未指定 classes|
|[之贪婪](../data/items/affixes.json)<br>gold_find_t1|后缀 / T1|属性　金币获取 10～20 %<br>分组　gold_find<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　belt、boots、ring<br>职业　未指定 classes|
|[之聚财](../data/items/affixes.json)<br>gold_find_t2|后缀 / T2|属性　金币获取 21～40 %<br>分组　gold_find<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　belt、boots、ring<br>职业　未指定 classes|
|[之敛金](../data/items/affixes.json)<br>gold_find_t3|后缀 / T3|属性　金币获取 41～60 %<br>分组　gold_find<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　belt、boots、ring<br>职业　未指定 classes|
|[之丰收](../data/items/affixes.json)<br>extra_drop_t3|后缀 / T3|属性　额外掉落 3～5 %<br>分组　extra_drop<br>入池　物等 ≥ 35 · 权重 30<br>适用标签　amulet、ring<br>职业　未指定 classes|
|[之冷静](../data/items/affixes.json)<br>cooldown_t1|后缀 / T1|属性　冷却缩减 3～5 %<br>分组　cooldown<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　helm、amulet<br>职业　未指定 classes|
|[之沉着](../data/items/affixes.json)<br>cooldown_t2|后缀 / T2|属性　冷却缩减 6～8 %<br>分组　cooldown<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　helm、amulet<br>职业　未指定 classes|
|[之永恒](../data/items/affixes.json)<br>cooldown_t3|后缀 / T3|属性　冷却缩减 9～12 %<br>分组　cooldown<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　helm、amulet<br>职业　未指定 classes|
|[之扩张](../data/items/affixes.json)<br>skill_area_t1|后缀 / T1|属性　技能范围 5～10 %<br>分组　skill_area<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、helm<br>职业　未指定 classes|
|[之震荡](../data/items/affixes.json)<br>skill_area_t2|后缀 / T2|属性　技能范围 11～15 %<br>分组　skill_area<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、helm<br>职业　未指定 classes|
|[之天崩](../data/items/affixes.json)<br>skill_area_t3|后缀 / T3|属性　技能范围 16～20 %<br>分组　skill_area<br>入池　物等 ≥ 35 · 权重 33<br>适用标签　weapon、helm<br>职业　未指定 classes|
|[秘法的](../data/items/affixes.json)<br>spell_dmg_t1|前缀 / T1|属性　法术增强 8～15 %<br>分组　spell_dmg<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　caster<br>职业　未指定 classes|
|[奥术的](../data/items/affixes.json)<br>spell_dmg_t2|前缀 / T2|属性　法术增强 12～22 %<br>分组　spell_dmg<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　caster<br>职业　未指定 classes|
|[星辰的](../data/items/affixes.json)<br>spell_dmg_t3|前缀 / T3|属性　法术增强 18～30 %<br>分组　spell_dmg<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　caster<br>职业　未指定 classes|
|[奥秘的](../data/items/affixes.json)<br>spell_dmg_t4|前缀 / T4|属性　法术增强 25～40 %<br>分组　spell_dmg<br>入池　物等 ≥ 50 · 权重 100<br>适用标签　caster<br>职业　未指定 classes|
|[天启的](../data/items/affixes.json)<br>spell_dmg_t5|前缀 / T5|属性　法术增强 32～50 %<br>分组　spell_dmg<br>入池　物等 ≥ 62 · 权重 100 · 回响<br>适用标签　caster<br>职业　未指定 classes|
|[低语的](../data/items/affixes.json)<br>jewel_spell_t1|前缀 / T1|属性　法术增强 3～6 %<br>分组　jewel_spell<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　amulet、ring<br>职业　元素法师、死灵法师|
|[咒文的](../data/items/affixes.json)<br>jewel_spell_t2|前缀 / T2|属性　法术增强 5～8 %<br>分组　jewel_spell<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　amulet、ring<br>职业　元素法师、死灵法师|
|[秘术的](../data/items/affixes.json)<br>jewel_spell_t3|前缀 / T3|属性　法术增强 6～10 %<br>分组　jewel_spell<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　amulet、ring<br>职业　元素法师、死灵法师|
|[奥义的](../data/items/affixes.json)<br>jewel_spell_t4|前缀 / T4|属性　法术增强 8～14 %<br>分组　jewel_spell<br>入池　物等 ≥ 50 · 权重 100<br>适用标签　amulet、ring<br>职业　元素法师、死灵法师|
|[星辰的](../data/items/affixes.json)<br>jewel_spell_t5|前缀 / T5|属性　法术增强 10～18 %<br>分组　jewel_spell<br>入池　物等 ≥ 62 · 权重 100 · 回响<br>适用标签　amulet、ring<br>职业　元素法师、死灵法师|
|[引魂的](../data/items/affixes.json)<br>jewel_minion_t1|前缀 / T1|属性　召唤物伤害 2～4 %<br>分组　jewel_minion<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　amulet、ring<br>职业　死灵法师|
|[役鬼的](../data/items/affixes.json)<br>jewel_minion_t2|前缀 / T2|属性　召唤物伤害 3～5 %<br>分组　jewel_minion<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　amulet、ring<br>职业　死灵法师|
|[号令的](../data/items/affixes.json)<br>jewel_minion_t3|前缀 / T3|属性　召唤物伤害 4～6 %<br>分组　jewel_minion<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　amulet、ring<br>职业　死灵法师|
|[葬主的](../data/items/affixes.json)<br>jewel_minion_t4|前缀 / T4|属性　召唤物伤害 5～8 %<br>分组　jewel_minion<br>入池　物等 ≥ 50 · 权重 100<br>适用标签　amulet、ring<br>职业　死灵法师|
|[万骨的](../data/items/affixes.json)<br>jewel_minion_t5|前缀 / T5|属性　召唤物伤害 6～11 %<br>分组　jewel_minion<br>入池　物等 ≥ 62 · 权重 100 · 回响<br>适用标签　amulet、ring<br>职业　死灵法师|
|[疾射的](../data/items/affixes.json)<br>proj_dmg_t1|前缀 / T1|属性　投射伤害 6～12 %<br>分组　proj_dmg<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　caster<br>职业　未指定 classes|
|[穿云的](../data/items/affixes.json)<br>proj_dmg_t2|前缀 / T2|属性　投射伤害 10～18 %<br>分组　proj_dmg<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　caster<br>职业　未指定 classes|
|[贯日的](../data/items/affixes.json)<br>proj_dmg_t3|前缀 / T3|属性　投射伤害 14～24 %<br>分组　proj_dmg<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　caster<br>职业　未指定 classes|
|[流星的](../data/items/affixes.json)<br>proj_dmg_t4|前缀 / T4|属性　投射伤害 18～32 %<br>分组　proj_dmg<br>入池　物等 ≥ 50 · 权重 100<br>适用标签　caster<br>职业　未指定 classes|
|[陨落的](../data/items/affixes.json)<br>proj_dmg_t5|前缀 / T5|属性　投射伤害 22～40 %<br>分组　proj_dmg<br>入池　物等 ≥ 62 · 权重 100 · 回响<br>适用标签　caster<br>职业　未指定 classes|
|[波荡的](../data/items/affixes.json)<br>area_dmg_t1|前缀 / T1|属性　范围伤害 6～12 %<br>分组　area_dmg<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　caster<br>职业　未指定 classes|
|[轰鸣的](../data/items/affixes.json)<br>area_dmg_t2|前缀 / T2|属性　范围伤害 10～18 %<br>分组　area_dmg<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　caster<br>职业　未指定 classes|
|[崩裂的](../data/items/affixes.json)<br>area_dmg_t3|前缀 / T3|属性　范围伤害 14～24 %<br>分组　area_dmg<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　caster<br>职业　未指定 classes|
|[浩劫的](../data/items/affixes.json)<br>area_dmg_t4|前缀 / T4|属性　范围伤害 18～32 %<br>分组　area_dmg<br>入池　物等 ≥ 50 · 权重 100<br>适用标签　caster<br>职业　未指定 classes|
|[天倾的](../data/items/affixes.json)<br>area_dmg_t5|前缀 / T5|属性　范围伤害 22～40 %<br>分组　area_dmg<br>入池　物等 ≥ 62 · 权重 100 · 回响<br>适用标签　caster<br>职业　未指定 classes|
|[绵延的](../data/items/affixes.json)<br>dot_dmg_t1|前缀 / T1|属性　持续伤害 6～12 %<br>分组　dot_dmg<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　caster<br>职业　元素法师|
|[蚀骨的](../data/items/affixes.json)<br>dot_dmg_t2|前缀 / T2|属性　持续伤害 10～18 %<br>分组　dot_dmg<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　caster<br>职业　元素法师|
|[不灭的](../data/items/affixes.json)<br>dot_dmg_t3|前缀 / T3|属性　持续伤害 14～24 %<br>分组　dot_dmg<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　caster<br>职业　元素法师|
|[蚀骨的](../data/items/affixes.json)<br>dot_dmg_t4|前缀 / T4|属性　持续伤害 18～32 %<br>分组　dot_dmg<br>入池　物等 ≥ 50 · 权重 100<br>适用标签　caster<br>职业　元素法师|
|[凋零的](../data/items/affixes.json)<br>dot_dmg_t5|前缀 / T5|属性　持续伤害 22～40 %<br>分组　dot_dmg<br>入池　物等 ≥ 62 · 权重 100 · 回响<br>适用标签　caster<br>职业　元素法师|
|[之分裂](../data/items/affixes.json)<br>extra_proj_t2|后缀 / T2|属性　多射一发 1<br>分组　extra_proj<br>入池　物等 ≥ 15 · 权重 18<br>适用标签　caster<br>职业　未指定 classes|
|[之群星](../data/items/affixes.json)<br>extra_proj_t3|后缀 / T3|属性　多射一发 1～2<br>分组　extra_proj<br>入池　物等 ≥ 35 · 权重 9<br>适用标签　caster<br>职业　未指定 classes|
|[之穿刺](../data/items/affixes.json)<br>proj_pierce_t1|后缀 / T1|属性　穿透 1<br>分组　proj_pierce<br>入池　物等 ≥ 1 · 权重 50<br>适用标签　caster<br>职业　未指定 classes|
|[之贯穿](../data/items/affixes.json)<br>proj_pierce_t2|后缀 / T2|属性　穿透 1～2<br>分组　proj_pierce<br>入池　物等 ≥ 15 · 权重 30<br>适用标签　caster<br>职业　未指定 classes|
|[之透骨](../data/items/affixes.json)<br>proj_pierce_t3|后缀 / T3|属性　穿透 2～3<br>分组　proj_pierce<br>入池　物等 ≥ 35 · 权重 15<br>适用标签　caster<br>职业　未指定 classes|
|[之延续](../data/items/affixes.json)<br>duration_t1|后缀 / T1|属性　持续时间 8～15 %<br>分组　duration<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　caster<br>职业　元素法师|
|[之长明](../data/items/affixes.json)<br>duration_t2|后缀 / T2|属性　持续时间 16～25 %<br>分组　duration<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　caster<br>职业　元素法师|
|[之永燃](../data/items/affixes.json)<br>duration_t3|后缀 / T3|属性　持续时间 26～40 %<br>分组　duration<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　caster<br>职业　元素法师|
|[之绵长](../data/items/affixes.json)<br>duration_t4|后缀 / T4|属性　持续时间 30～45 %<br>分组　duration<br>入池　物等 ≥ 50 · 权重 100<br>适用标签　caster<br>职业　元素法师|
|[之永续](../data/items/affixes.json)<br>duration_t5|后缀 / T5|属性　持续时间 35～50 %<br>分组　duration<br>入池　物等 ≥ 62 · 权重 100 · 回响<br>适用标签　caster<br>职业　元素法师|
|[之迅咒](../data/items/affixes.json)<br>cast_speed_t1|后缀 / T1|属性　施法速度 4～8 %<br>分组　cast_speed<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　caster<br>职业　未指定 classes|
|[之疾咒](../data/items/affixes.json)<br>cast_speed_t2|后缀 / T2|属性　施法速度 6～10 %<br>分组　cast_speed<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　caster<br>职业　未指定 classes|
|[之瞬咒](../data/items/affixes.json)<br>cast_speed_t3|后缀 / T3|属性　施法速度 8～12 %<br>分组　cast_speed<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　caster<br>职业　未指定 classes|
|[之吟唱](../data/items/affixes.json)<br>cast_speed_t4|后缀 / T4|属性　施法速度 10～15 %<br>分组　cast_speed<br>入池　物等 ≥ 50 · 权重 100<br>适用标签　caster<br>职业　未指定 classes|
|[之瞬念](../data/items/affixes.json)<br>cast_speed_t5|后缀 / T5|属性　施法速度 12～18 %<br>分组　cast_speed<br>入池　物等 ≥ 62 · 权重 100 · 回响<br>适用标签　caster<br>职业　未指定 classes|
|[之骨鼓](../data/items/affixes.json)<br>minion_speed_t1|后缀 / T1|属性　召唤物攻击速度 3～6 %<br>分组　minion_speed<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　caster<br>职业　死灵法师|
|[之战鼓](../data/items/affixes.json)<br>minion_speed_t2|后缀 / T2|属性　召唤物攻击速度 5～8 %<br>分组　minion_speed<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　caster<br>职业　死灵法师|
|[之催魂](../data/items/affixes.json)<br>minion_speed_t3|后缀 / T3|属性　召唤物攻击速度 6～9 %<br>分组　minion_speed<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　caster<br>职业　死灵法师|
|[之亡潮](../data/items/affixes.json)<br>minion_speed_t4|后缀 / T4|属性　召唤物攻击速度 8～11 %<br>分组　minion_speed<br>入池　物等 ≥ 50 · 权重 100<br>适用标签　caster<br>职业　死灵法师|
|[之不息](../data/items/affixes.json)<br>minion_speed_t5|后缀 / T5|属性　召唤物攻击速度 9～14 %<br>分组　minion_speed<br>入池　物等 ≥ 62 · 权重 100 · 回响<br>适用标签　caster<br>职业　死灵法师|
|[之余烬](../data/items/affixes.json)<br>burn_dmg_t1|后缀 / T1|属性　燃烧伤害 10～20 %<br>分组　burn_dmg<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　caster<br>职业　元素法师|
|[之烈焰](../data/items/affixes.json)<br>burn_dmg_t2|后缀 / T2|属性　燃烧伤害 21～35 %<br>分组　burn_dmg<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　caster<br>职业　元素法师|
|[之焚天](../data/items/affixes.json)<br>burn_dmg_t3|后缀 / T3|属性　燃烧伤害 36～50 %<br>分组　burn_dmg<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　caster<br>职业　元素法师|
|[之焚烧](../data/items/affixes.json)<br>burn_dmg_t4|后缀 / T4|属性　燃烧伤害 40～60 %<br>分组　burn_dmg<br>入池　物等 ≥ 50 · 权重 100<br>适用标签　caster<br>职业　元素法师|
|[之业火](../data/items/affixes.json)<br>burn_dmg_t5|后缀 / T5|属性　燃烧伤害 45～70 %<br>分组　burn_dmg<br>入池　物等 ≥ 62 · 权重 100 · 回响<br>适用标签　caster<br>职业　元素法师|
|[之霜寒](../data/items/affixes.json)<br>freeze_chance_t1|后缀 / T1|属性　冻住几率 3～5 %<br>分组　freeze_chance<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　caster<br>职业　元素法师|
|[之冰封](../data/items/affixes.json)<br>freeze_chance_t2|后缀 / T2|属性　冻住几率 6～9 %<br>分组　freeze_chance<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　caster<br>职业　元素法师|
|[之永冻](../data/items/affixes.json)<br>freeze_chance_t3|后缀 / T3|属性　冻住几率 10～15 %<br>分组　freeze_chance<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　caster<br>职业　元素法师|
|[之导电](../data/items/affixes.json)<br>shock_jumps_t1|后缀 / T1|属性　感电导电 1<br>分组　shock_jumps<br>入池　物等 ≥ 1 · 权重 60<br>适用标签　caster<br>职业　元素法师|
|[之雷链](../data/items/affixes.json)<br>shock_jumps_t2|后缀 / T2|属性　感电导电 1～2<br>分组　shock_jumps<br>入池　物等 ≥ 15 · 权重 36<br>适用标签　caster<br>职业　元素法师|
|[之天殛](../data/items/affixes.json)<br>shock_jumps_t3|后缀 / T3|属性　感电导电 2～3<br>分组　shock_jumps<br>入池　物等 ≥ 35 · 权重 18<br>适用标签　caster<br>职业　元素法师|
|[火球的](../data/items/affixes.json)<br>skill_fireball_t1|前缀 / T1|属性　火球等级 1<br>分组　skill_fireball<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[炎爆的](../data/items/affixes.json)<br>skill_fireball_t2|前缀 / T2|属性　火球等级 1～2<br>分组　skill_fireball<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[喷火的](../data/items/affixes.json)<br>skill_flame_jet_t1|前缀 / T1|属性　烈焰喷射等级 1<br>分组　skill_flame_jet<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[炎息的](../data/items/affixes.json)<br>skill_flame_jet_t2|前缀 / T2|属性　烈焰喷射等级 1～2<br>分组　skill_flame_jet<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[陨星的](../data/items/affixes.json)<br>skill_meteor_t1|前缀 / T1|属性　流星等级 1<br>分组　skill_meteor<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[天火的](../data/items/affixes.json)<br>skill_meteor_t2|前缀 / T2|属性　流星等级 1～2<br>分组　skill_meteor<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[引燃的](../data/items/affixes.json)<br>skill_combust_t1|前缀 / T1|属性　燃尽等级 1<br>分组　skill_combust<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[焚尽的](../data/items/affixes.json)<br>skill_combust_t2|前缀 / T2|属性　燃尽等级 1～2<br>分组　skill_combust<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[霜环的](../data/items/affixes.json)<br>skill_frost_nova_t1|前缀 / T1|属性　冰霜新星等级 1<br>分组　skill_frost_nova<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[凛冬的](../data/items/affixes.json)<br>skill_frost_nova_t2|前缀 / T2|属性　冰霜新星等级 1～2<br>分组　skill_frost_nova<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[冰晶的](../data/items/affixes.json)<br>skill_ice_turret_t1|前缀 / T1|属性　冰晶塔等级 1<br>分组　skill_ice_turret<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[霜塔的](../data/items/affixes.json)<br>skill_ice_turret_t2|前缀 / T2|属性　冰晶塔等级 1～2<br>分组　skill_ice_turret<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[冰笼的](../data/items/affixes.json)<br>skill_ice_prison_t1|前缀 / T1|属性　冰牢等级 1<br>分组　skill_ice_prison<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[冰狱的](../data/items/affixes.json)<br>skill_ice_prison_t2|前缀 / T2|属性　冰牢等级 1～2<br>分组　skill_ice_prison<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[冰锥的](../data/items/affixes.json)<br>skill_ice_lance_t1|前缀 / T1|属性　冰锥等级 1<br>分组　skill_ice_lance<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[寒枪的](../data/items/affixes.json)<br>skill_ice_lance_t2|前缀 / T2|属性　冰锥等级 1～2<br>分组　skill_ice_lance<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[电链的](../data/items/affixes.json)<br>skill_chain_lightning_t1|前缀 / T1|属性　连锁闪电等级 1<br>分组　skill_chain_lightning<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[雷蛇的](../data/items/affixes.json)<br>skill_chain_lightning_t2|前缀 / T2|属性　连锁闪电等级 1～2<br>分组　skill_chain_lightning<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[静电的](../data/items/affixes.json)<br>skill_static_field_t1|前缀 / T1|属性　静电力场等级 1<br>分组　skill_static_field<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[磁暴的](../data/items/affixes.json)<br>skill_static_field_t2|前缀 / T2|属性　静电力场等级 1～2<br>分组　skill_static_field<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[雷云的](../data/items/affixes.json)<br>skill_thunderstorm_t1|前缀 / T1|属性　雷暴等级 1<br>分组　skill_thunderstorm<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[天雷的](../data/items/affixes.json)<br>skill_thunderstorm_t2|前缀 / T2|属性　雷暴等级 1～2<br>分组　skill_thunderstorm<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[瞬移的](../data/items/affixes.json)<br>skill_teleport_t1|前缀 / T1|属性　传送等级 1<br>分组　skill_teleport<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[跃迁的](../data/items/affixes.json)<br>skill_teleport_t2|前缀 / T2|属性　传送等级 1～2<br>分组　skill_teleport<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[护法的](../data/items/affixes.json)<br>skill_mana_shield_t1|前缀 / T1|属性　法力护盾等级 1<br>分组　skill_mana_shield<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[守心的](../data/items/affixes.json)<br>skill_mana_shield_t2|前缀 / T2|属性　法力护盾等级 1～2<br>分组　skill_mana_shield<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[温暖的](../data/items/affixes.json)<br>skill_warmth_t1|前缀 / T1|属性　温暖等级 1<br>分组　skill_warmth<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[炉心的](../data/items/affixes.json)<br>skill_warmth_t2|前缀 / T2|属性　温暖等级 1～2<br>分组　skill_warmth<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[共鸣的](../data/items/affixes.json)<br>skill_resonance_t1|前缀 / T1|属性　元素共鸣等级 1<br>分组　skill_resonance<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[合鸣的](../data/items/affixes.json)<br>skill_resonance_t2|前缀 / T2|属性　元素共鸣等级 1～2<br>分组　skill_resonance<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[交替的](../data/items/affixes.json)<br>skill_alternation_t1|前缀 / T1|属性　元素交替等级 1<br>分组　skill_alternation<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[轮转的](../data/items/affixes.json)<br>skill_alternation_t2|前缀 / T2|属性　元素交替等级 1～2<br>分组　skill_alternation<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[骨肉的](../data/items/affixes.json)<br>minion_life_t1|前缀 / T1|属性　召唤物生命 5～8 %<br>分组　minion_life<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　caster<br>职业　死灵法师|
|[不朽的](../data/items/affixes.json)<br>minion_life_t2|前缀 / T2|属性　召唤物生命 9～14 %<br>分组　minion_life<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　caster<br>职业　死灵法师|
|[亡军的](../data/items/affixes.json)<br>minion_life_t3|前缀 / T3|属性　召唤物生命 14～22 %<br>分组　minion_life<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　caster<br>职业　死灵法师|
|[死魂的](../data/items/affixes.json)<br>minion_life_t4|前缀 / T4|属性　召唤物生命 17～26 %<br>分组　minion_life<br>入池　物等 ≥ 50 · 权重 100<br>适用标签　caster<br>职业　死灵法师|
|[冥府的](../data/items/affixes.json)<br>minion_life_t5|前缀 / T5|属性　召唤物生命 20～30 %<br>分组　minion_life<br>入池　物等 ≥ 62 · 权重 100 · 回响<br>适用标签　caster<br>职业　死灵法师|
|[吸髓的](../data/items/affixes.json)<br>minion_leech_t2|后缀 / T2|属性　召唤物吸血 2～3 %<br>分组　minion_leech<br>入池　物等 ≥ 15 · 权重 60<br>适用标签　skull、amulet<br>职业　死灵法师|
|[噬血的](../data/items/affixes.json)<br>minion_leech_t3|后缀 / T3|属性　召唤物吸血 3～4 %<br>分组　minion_leech<br>入池　物等 ≥ 35 · 权重 60<br>适用标签　skull、amulet<br>职业　死灵法师|
|[饮魂的](../data/items/affixes.json)<br>minion_leech_t4|后缀 / T4|属性　召唤物吸血 4～6 %<br>分组　minion_leech<br>入池　物等 ≥ 50 · 权重 60<br>适用标签　skull、amulet<br>职业　死灵法师|
|[冥饕的](../data/items/affixes.json)<br>minion_leech_t5|后缀 / T5|属性　召唤物吸血 5～7 %<br>分组　minion_leech<br>入池　物等 ≥ 62 · 权重 60 · 回响<br>适用标签　skull、amulet<br>职业　死灵法师|
|[驱使的](../data/items/affixes.json)<br>minion_dmg_t1|前缀 / T1|属性　召唤物伤害 5～8 %<br>分组　minion_dmg<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　caster<br>职业　死灵法师|
|[统御的](../data/items/affixes.json)<br>minion_dmg_t2|前缀 / T2|属性　召唤物伤害 9～14 %<br>分组　minion_dmg<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　caster<br>职业　死灵法师|
|[冥王的](../data/items/affixes.json)<br>minion_dmg_t3|前缀 / T3|属性　召唤物伤害 14～22 %<br>分组　minion_dmg<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　caster<br>职业　死灵法师|
|[亡军的](../data/items/affixes.json)<br>minion_dmg_t4|前缀 / T4|属性　召唤物伤害 17～26 %<br>分组　minion_dmg<br>入池　物等 ≥ 50 · 权重 100<br>适用标签　caster<br>职业　死灵法师|
|[冥王的](../data/items/affixes.json)<br>minion_dmg_t5|前缀 / T5|属性　召唤物伤害 20～30 %<br>分组　minion_dmg<br>入池　物等 ≥ 62 · 权重 100 · 回响<br>适用标签　caster<br>职业　死灵法师|
|[之蔓延](../data/items/affixes.json)<br>curse_area_t1|后缀 / T1|属性　诅咒范围 10～20 %<br>分组　curse_area<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　caster<br>职业　死灵法师|
|[之笼罩](../data/items/affixes.json)<br>curse_area_t2|后缀 / T2|属性　诅咒范围 21～30 %<br>分组　curse_area<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　caster<br>职业　死灵法师|
|[之遮天](../data/items/affixes.json)<br>curse_area_t3|后缀 / T3|属性　诅咒范围 31～45 %<br>分组　curse_area<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　caster<br>职业　死灵法师|
|[之缠绕](../data/items/affixes.json)<br>curse_time_t1|后缀 / T1|属性　诅咒时间 10～20 %<br>分组　curse_time<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　caster<br>职业　死灵法师|
|[之纠缠](../data/items/affixes.json)<br>curse_time_t2|后缀 / T2|属性　诅咒时间 21～30 %<br>分组　curse_time<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　caster<br>职业　死灵法师|
|[之不散](../data/items/affixes.json)<br>curse_time_t3|后缀 / T3|属性　诅咒时间 31～45 %<br>分组　curse_time<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　caster<br>职业　死灵法师|
|[之怒吼](../data/items/affixes.json)<br>shout_time_t1|后缀 / T1|属性　战吼时间 10～20 %<br>分组　shout_time<br>入池　物等 ≥ 1 · 权重 100<br>适用标签　helm、amulet、belt<br>职业　狂战士|
|[之咆哮](../data/items/affixes.json)<br>shout_time_t2|后缀 / T2|属性　战吼时间 21～30 %<br>分组　shout_time<br>入池　物等 ≥ 15 · 权重 100<br>适用标签　helm、amulet、belt<br>职业　狂战士|
|[之雷鸣](../data/items/affixes.json)<br>shout_time_t3|后缀 / T3|属性　战吼时间 31～45 %<br>分组　shout_time<br>入池　物等 ≥ 35 · 权重 100<br>适用标签　helm、amulet、belt<br>职业　狂战士|
|[白骨的](../data/items/affixes.json)<br>skill_raise_skeleton_t1|前缀 / T1|属性　骷髅战士等级 1<br>分组　skill_raise_skeleton<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[骨兵的](../data/items/affixes.json)<br>skill_raise_skeleton_t2|前缀 / T2|属性　骷髅战士等级 1～2<br>分组　skill_raise_skeleton<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[骨弓的](../data/items/affixes.json)<br>skill_raise_archer_t1|前缀 / T1|属性　骷髅弓手等级 1<br>分组　skill_raise_archer<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[箭冢的](../data/items/affixes.json)<br>skill_raise_archer_t2|前缀 / T2|属性　骷髅弓手等级 1～2<br>分组　skill_raise_archer<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[骨像的](../data/items/affixes.json)<br>skill_bone_golem_t1|前缀 / T1|属性　骨魔像等级 1<br>分组　skill_bone_golem<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[巨骸的](../data/items/affixes.json)<br>skill_bone_golem_t2|前缀 / T2|属性　骨魔像等级 1～2<br>分组　skill_bone_golem<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[献祭的](../data/items/affixes.json)<br>skill_sacrifice_t1|前缀 / T1|属性　献祭等级 1<br>分组　skill_sacrifice<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[殉葬的](../data/items/affixes.json)<br>skill_sacrifice_t2|前缀 / T2|属性　献祭等级 1～2<br>分组　skill_sacrifice<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[驭亡的](../data/items/affixes.json)<br>skill_minion_mastery_t1|前缀 / T1|属性　亡灵精通等级 1<br>分组　skill_minion_mastery<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[亡主的](../data/items/affixes.json)<br>skill_minion_mastery_t2|前缀 / T2|属性　亡灵精通等级 1～2<br>分组　skill_minion_mastery<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[骨矛的](../data/items/affixes.json)<br>skill_bone_spear_t1|前缀 / T1|属性　骨矛等级 1<br>分组　skill_bone_spear<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[穿骨的](../data/items/affixes.json)<br>skill_bone_spear_t2|前缀 / T2|属性　骨矛等级 1～2<br>分组　skill_bone_spear<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[骨灵的](../data/items/affixes.json)<br>skill_bone_spirit_t1|前缀 / T1|属性　骨灵等级 1<br>分组　skill_bone_spirit<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[游魂的](../data/items/affixes.json)<br>skill_bone_spirit_t2|前缀 / T2|属性　骨灵等级 1～2<br>分组　skill_bone_spirit<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[尸爆的](../data/items/affixes.json)<br>skill_corpse_explosion_t1|前缀 / T1|属性　尸爆等级 1<br>分组　skill_corpse_explosion<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[裂尸的](../data/items/affixes.json)<br>skill_corpse_explosion_t2|前缀 / T2|属性　尸爆等级 1～2<br>分组　skill_corpse_explosion<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[收魂的](../data/items/affixes.json)<br>skill_soul_harvest_t1|前缀 / T1|属性　收魂等级 1<br>分组　skill_soul_harvest<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[噬魂的](../data/items/affixes.json)<br>skill_soul_harvest_t2|前缀 / T2|属性　收魂等级 1～2<br>分组　skill_soul_harvest<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[加深的](../data/items/affixes.json)<br>skill_amplify_t1|前缀 / T1|属性　伤害加深等级 1<br>分组　skill_amplify<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[破败的](../data/items/affixes.json)<br>skill_amplify_t2|前缀 / T2|属性　伤害加深等级 1～2<br>分组　skill_amplify<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[衰老的](../data/items/affixes.json)<br>skill_decrepify_t1|前缀 / T1|属性　衰老等级 1<br>分组　skill_decrepify<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[枯朽的](../data/items/affixes.json)<br>skill_decrepify_t2|前缀 / T2|属性　衰老等级 1～2<br>分组　skill_decrepify<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[饥渴的](../data/items/affixes.json)<br>skill_thirst_t1|前缀 / T1|属性　饥渴等级 1<br>分组　skill_thirst<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[嗜血的](../data/items/affixes.json)<br>skill_thirst_t2|前缀 / T2|属性　饥渴等级 1～2<br>分组　skill_thirst<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[尸变的](../data/items/affixes.json)<br>skill_reanimate_t1|前缀 / T1|属性　尸变等级 1<br>分组　skill_reanimate<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[起尸的](../data/items/affixes.json)<br>skill_reanimate_t2|前缀 / T2|属性　尸变等级 1～2<br>分组　skill_reanimate<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[恐慌的](../data/items/affixes.json)<br>skill_terror_t1|前缀 / T1|属性　恐慌等级 1<br>分组　skill_terror<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[惊魂的](../data/items/affixes.json)<br>skill_terror_t2|前缀 / T2|属性　恐慌等级 1～2<br>分组　skill_terror<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[咒延的](../data/items/affixes.json)<br>skill_curse_reach_t1|前缀 / T1|属性　诅咒延伸等级 1<br>分组　skill_curse_reach<br>入池　物等 ≥ 1 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|
|[咒蔓的](../data/items/affixes.json)<br>skill_curse_reach_t2|前缀 / T2|属性　诅咒延伸等级 1～2<br>分组　skill_curse_reach<br>入池　物等 ≥ 15 · 权重 33<br>适用标签　weapon、caster、helm、amulet<br>职业　未指定 classes|

## 符文之语

|名称 / ID|分类|规则与参数|
|---|---|---|
|[余烬](../data/items/runewords.json)<br>rw_embers|2 孔 / weapon|顺序　烬 → 霆<br>需求基准　6<br>额外属性　增强伤害 25 % · 火焰伤害 4 hit · 攻击速度 10 %|
|[铁壁](../data/items/runewords.json)<br>rw_bulwark|2 孔 / shield|顺序　霜 → 锋<br>需求基准　15<br>额外属性　增强防御 50 % · 格挡率 10 %<br>效果　格挡时获得怒气|
|[雷霆](../data/items/runewords.json)<br>rw_thunder|3 孔 / two_hand|顺序　霆 → 锋 → 迅<br>需求基准　21<br>额外属性　增强伤害 35 % · 闪电伤害 6 hit<br>效果　重击召唤落雷|
|[战神低语](../data/items/runewords.json)<br>rw_whisper|2 孔 / helm|顺序　噬 → 怒<br>需求基准　30<br>额外属性　战吼等级 3 · 生命 10 life|
|[不屈](../data/items/runewords.json)<br>rw_unbowed|3 孔 / armor|顺序　锋 → 噬 → 王<br>需求基准　38<br>额外属性　增强防御 100 % · 全部技能 1 · 全抗性 20 %<br>效果　不会被打出硬直|
|[澄心](../data/items/runewords.json)<br>rw_clarity|3 孔 / staff|顺序　霆 → 霜 → 怒<br>需求基准　30<br>额外属性　怒气上限 20 · 怒气回复 3 · 法术增强 25 %<br>效果　法力护盾每点法力多挡一半|
|[凛冬](../data/items/runewords.json)<br>rw_rime|2 孔 / wand|顺序　霜 → 迅<br>需求基准　18<br>额外属性　法术增强 18 % · 冻住几率 6 %<br>效果　冰冷的时间 +50%|
|[骨径](../data/items/runewords.json)<br>rw_bonepath|2 孔 / wand|顺序　蚀 → 锋<br>需求基准　15<br>额外属性　法术增强 15 % · 投射伤害 12 % · 穿透 1|
|[食腐](../data/items/runewords.json)<br>rw_feast|2 孔 / helm|顺序　蚀 → 噬<br>需求基准　21<br>额外属性　收魂等级 2 · 生命 8 life<br>效果　收魂回的法力多一半，尸爆范围大 25%|
|[庇护](../data/items/runewords.json)<br>rw_shelter|3 孔 / armor|顺序　烬 → 霜 → 霆<br>需求基准　8<br>额外属性　全抗性 12 % · 生命 4 life|

## 镶嵌材料

|名称 / ID|分类|规则与参数|
|---|---|---|
|[烬](../data/items/runes.json)<br>rune_ember|符文|掉落等级　1<br>武器　火焰伤害 2 hit<br>防具　生命 6 life<br>副手　火焰抗性 15 %|
|[霜](../data/items/runes.json)<br>rune_frost|符文|掉落等级　3<br>武器　冰冷伤害 2 hit<br>防具　增强防御 10 %<br>副手　冰冷抗性 15 %|
|[霆](../data/items/runes.json)<br>rune_thunder|符文|掉落等级　5<br>武器　闪电伤害 2 hit<br>防具　怒气上限 5<br>副手　闪电抗性 15 %|
|[蚀](../data/items/runes.json)<br>rune_blight|符文|掉落等级　8<br>武器　毒素伤害 6 hit<br>防具　生命回复 0.5 life<br>副手　毒素抗性 15 %|
|[锋](../data/items/runes.json)<br>rune_edge|符文|掉落等级　15<br>武器　增强伤害 15 %<br>防具　护甲 6 armor<br>副手　格挡率 5 %|
|[迅](../data/items/runes.json)<br>rune_swift|符文|掉落等级　18<br>武器　攻击速度 10 %<br>防具　移动速度 5 %<br>副手　格挡率 8 %|
|[噬](../data/items/runes.json)<br>rune_devour|符文|掉落等级　21<br>武器　生命偷取 3 %<br>防具　击中获得怒气 2<br>副手　生命回复 0.6 life|
|[怒](../data/items/runes.json)<br>rune_wrath|符文|掉落等级　30<br>武器　暴击伤害 20 %<br>防具　技能消耗减免 10 %<br>副手　全抗性 10 %|
|[运](../data/items/runes.json)<br>rune_fortune|符文|掉落等级　34<br>武器　寻宝 15 %<br>防具　寻宝 15 %<br>副手　寻宝 15 %|
|[王](../data/items/runes.json)<br>rune_king|符文|掉落等级　38<br>武器　增强伤害 30 %<br>防具　全部技能 1<br>副手　全抗性 15 %|
|[碎裂的红宝石](../data/items/gems.json)<br>gem_ruby_1|宝石|掉落等级　1<br>武器　火焰伤害 2 hit<br>防具　生命 4 life<br>副手　火焰抗性 8 %|
|[红宝石](../data/items/gems.json)<br>gem_ruby_2|宝石|掉落等级　12<br>武器　火焰伤害 3 hit<br>防具　生命 6 life<br>副手　火焰抗性 12 %|
|[完美的红宝石](../data/items/gems.json)<br>gem_ruby_3|宝石|掉落等级　25<br>武器　火焰伤害 5 hit<br>防具　生命 8 life<br>副手　火焰抗性 18 %|
|[碎裂的蓝宝石](../data/items/gems.json)<br>gem_sapphire_1|宝石|掉落等级　1<br>武器　冰冷伤害 2 hit<br>防具　怒气上限 10<br>副手　冰冷抗性 8 %|
|[蓝宝石](../data/items/gems.json)<br>gem_sapphire_2|宝石|掉落等级　12<br>武器　冰冷伤害 3 hit<br>防具　怒气上限 20<br>副手　冰冷抗性 12 %|
|[完美的蓝宝石](../data/items/gems.json)<br>gem_sapphire_3|宝石|掉落等级　25<br>武器　冰冷伤害 5 hit<br>防具　怒气上限 30<br>副手　冰冷抗性 18 %|
|[碎裂的黄宝石](../data/items/gems.json)<br>gem_topaz_1|宝石|掉落等级　1<br>武器　闪电伤害 2 hit<br>防具　寻宝 10 %<br>副手　闪电抗性 8 %|
|[黄宝石](../data/items/gems.json)<br>gem_topaz_2|宝石|掉落等级　12<br>武器　闪电伤害 3 hit<br>防具　寻宝 20 %<br>副手　闪电抗性 12 %|
|[完美的黄宝石](../data/items/gems.json)<br>gem_topaz_3|宝石|掉落等级　25<br>武器　闪电伤害 5 hit<br>防具　寻宝 30 %<br>副手　闪电抗性 18 %|
|[碎裂的翡翠](../data/items/gems.json)<br>gem_emerald_1|宝石|掉落等级　1<br>武器　毒素伤害 6 hit<br>防具　生命回复 0.4 life<br>副手　毒素抗性 8 %|
|[翡翠](../data/items/gems.json)<br>gem_emerald_2|宝石|掉落等级　12<br>武器　毒素伤害 9 hit<br>防具　生命回复 0.6 life<br>副手　毒素抗性 12 %|
|[完美的翡翠](../data/items/gems.json)<br>gem_emerald_3|宝石|掉落等级　25<br>武器　毒素伤害 14 hit<br>防具　生命回复 0.9 life<br>副手　毒素抗性 18 %|
|[碎裂的钻石](../data/items/gems.json)<br>gem_diamond_1|宝石|掉落等级　1<br>武器　增强伤害 4 %<br>防具　增强防御 10 %<br>副手　全抗性 8 %|
|[钻石](../data/items/gems.json)<br>gem_diamond_2|宝石|掉落等级　12<br>武器　增强伤害 8 %<br>防具　增强防御 20 %<br>副手　全抗性 12 %|
|[完美的钻石](../data/items/gems.json)<br>gem_diamond_3|宝石|掉落等级　25<br>武器　增强伤害 14 %<br>防具　增强防御 30 %<br>副手　全抗性 18 %|

## 炼金

|名称 / ID|分类|规则与参数|
|---|---|---|
|[分解](../game/ui/screens/alchemy_screen.gd)<br>salvage|初始开放|做法　把不要的装备分解成精华。可以一次选多件，上锁的装备不会出现。<br>基础价格单位　0|
|[符文合成](../game/ui/screens/alchemy_screen.gd)<br>rune|初始开放|做法　3 个同样的符文合成 1 个高一级的符文。锋、迅、噬还要 1 颗碎裂宝石；怒、运、王还要 1 颗完美宝石和 1 个传奇精华。<br>基础价格单位　2|
|[宝石升级](../game/ui/screens/alchemy_screen.gd)<br>gem|完成 notes|做法　3 颗同样的宝石合成 1 颗高一级的宝石。<br>基础价格单位　1|
|[打孔](../game/ui/screens/alchemy_screen.gd)<br>socket|完成 notes|做法　给没有孔的白装或绿装打孔，孔数随机，不超过该部位的上限。需要 1 个魔法精华。<br>基础价格单位　7|
|[重铸](../game/ui/screens/alchemy_screen.gd)<br>reforge|完成 notes|做法　重新随机稀有装备的全部词缀，保留底材和物品等级。需要 1 个稀有精华。<br>基础价格单位　5|
|[附魔](../game/ui/screens/alchemy_screen.gd)<br>enchant|完成 notes|做法　只重洗装备的一条词缀。第一次选定一条之后，只能附魔这一条；每次费用翻倍。暗金和套装不能附魔。<br>基础价格单位　3.5|
|[暗金套装升级](../game/ui/screens/alchemy_screen.gd)<br>upgrade|完成 notes|做法　把背包里的一件暗金或套装件升到你现在的等级：属性跟着变强，原来掷得好不好不变，需求等级变成你现在的等级。暗金要 2 个传奇精华，套装件要 1 个。<br>基础价格单位　15|

## 属性字典

|名称 / ID|分类|规则与参数|
|---|---|---|
|[全部技能](../game/items/items.gd)<br>all_skills|属性|游戏格式　所有技能效果 +%d 级<br>相关词缀　all_skills_t3|
|[范围伤害](../game/items/items.gd)<br>area_dmg|属性|游戏格式　+%d%% 范围技能伤害<br>相关词缀　area_dmg_t1、area_dmg_t2、area_dmg_t3、area_dmg_t4、area_dmg_t5|
|[护甲](../game/items/items.gd)<br>armor_flat|armor|游戏格式　+%d 护甲<br>相关词缀　armor_flat_t1、armor_flat_t2、armor_flat_t3、armor_flat_t4、armor_flat_t5|
|[增强防御](../game/items/items.gd)<br>armor_pct|属性|游戏格式　+%d%% 增强防御<br>相关词缀　armor_pct_t1、armor_pct_t2、armor_pct_t3、armor_pct_t4、armor_pct_t5|
|[攻击速度](../game/items/items.gd)<br>atk_speed|属性|游戏格式　+%d%% 攻击速度<br>相关词缀　atk_speed_t1、atk_speed_t2、atk_speed_t3、atk_speed_t4、atk_speed_t5|
|[格挡率](../game/items/items.gd)<br>block|属性|游戏格式　+%d%% 格挡率<br>相关词缀　block_t1、block_t2、block_t3、block_t4、block_t5|
|[燃烧伤害](../game/items/items.gd)<br>burn_dmg|属性|游戏格式　+%d%% 燃烧伤害<br>相关词缀　burn_dmg_t1、burn_dmg_t2、burn_dmg_t3、burn_dmg_t4、burn_dmg_t5|
|[施法速度](../game/items/items.gd)<br>cast_speed|属性|游戏格式　+%d%% 施法速度<br>相关词缀　cast_speed_t1、cast_speed_t2、cast_speed_t3、cast_speed_t4、cast_speed_t5|
|[冰冷伤害](../game/items/items.gd)<br>cold_dmg|hit|游戏格式　+%d 冰冷伤害<br>相关词缀　cold_dmg_t1、cold_dmg_t2、cold_dmg_t3、cold_dmg_t4、cold_dmg_t5|
|[冷却缩减](../game/items/items.gd)<br>cooldown|属性|游戏格式　冷却缩减 %d%%<br>相关词缀　cooldown_t1、cooldown_t2、cooldown_t3|
|[怒气消耗](../game/items/items.gd)<br>cost_reduction|属性|游戏格式　技能怒气消耗 -%d%%<br>相关词缀　cost_reduction_t1、cost_reduction_t2、cost_reduction_t3|
|[暴击率](../game/items/items.gd)<br>crit_chance|属性|游戏格式　+%d%% 暴击率<br>相关词缀　crit_chance_t1、crit_chance_t2、crit_chance_t3、crit_chance_t4、crit_chance_t5|
|[暴击伤害](../game/items/items.gd)<br>crit_dmg|属性|游戏格式　+%d%% 暴击伤害<br>相关词缀　crit_dmg_t1、crit_dmg_t2、crit_dmg_t3、crit_dmg_t4、crit_dmg_t5|
|[诅咒范围](../game/items/items.gd)<br>curse_area|属性|游戏格式　+%d%% 诅咒范围<br>相关词缀　curse_area_t1、curse_area_t2、curse_area_t3|
|[诅咒时间](../game/items/items.gd)<br>curse_time|属性|游戏格式　+%d%% 诅咒时间<br>相关词缀　curse_time_t1、curse_time_t2、curse_time_t3|
|[持续伤害](../game/items/items.gd)<br>dot_dmg|属性|游戏格式　+%d%% 持续、地面、召唤技能的伤害<br>相关词缀　dot_dmg_t1、dot_dmg_t2、dot_dmg_t3、dot_dmg_t4、dot_dmg_t5|
|[持续时间](../game/items/items.gd)<br>duration|属性|游戏格式　+%d%% 持续、地面、召唤技能的时间<br>相关词缀　duration_t1、duration_t2、duration_t3、duration_t4、duration_t5|
|[额外掉落](../game/items/items.gd)<br>extra_drop|属性|游戏格式　击杀时 %d%% 几率额外掉落<br>相关词缀　extra_drop_t3|
|[多射一发](../game/items/items.gd)<br>extra_proj|属性|游戏格式　投射技能多射 %d 发<br>相关词缀　extra_proj_t2、extra_proj_t3|
|[火焰伤害](../game/items/items.gd)<br>fire_dmg|hit|游戏格式　+%d 火焰伤害<br>相关词缀　fire_dmg_t1、fire_dmg_t2、fire_dmg_t3、fire_dmg_t4、fire_dmg_t5|
|[冻住几率](../game/items/items.gd)<br>freeze_chance|属性|游戏格式　+%d%% 冻住几率<br>相关词缀　freeze_chance_t1、freeze_chance_t2、freeze_chance_t3|
|[金币获取](../game/items/items.gd)<br>gold_find|属性|游戏格式　+%d%% 金币获取<br>相关词缀　gold_find_t1、gold_find_t2、gold_find_t3|
|[生命](../game/items/items.gd)<br>life_max|life|游戏格式　+%d 生命<br>相关词缀　life_max_t1、life_max_t2、life_max_t3、life_max_t4、life_max_t5|
|[生命回复](../game/items/items.gd)<br>life_regen|life|游戏格式　+%d 生命回复<br>相关词缀　life_regen_t1、life_regen_t2、life_regen_t3、life_regen_t4、life_regen_t5|
|[生命偷取](../game/items/items.gd)<br>life_steal|属性|游戏格式　%d%% 生命偷取<br>相关词缀　life_steal_t1、life_steal_t2、life_steal_t3|
|[闪电伤害](../game/items/items.gd)<br>light_dmg|hit|游戏格式　+%d 闪电伤害<br>相关词缀　light_dmg_t1、light_dmg_t2、light_dmg_t3、light_dmg_t4、light_dmg_t5|
|[寻宝](../game/items/items.gd)<br>magic_find|属性|游戏格式　+%d%% 寻宝<br>相关词缀　magic_find_t1、magic_find_t2、magic_find_t3|
|[召唤数量](../game/items/items.gd)<br>minion_count|属性|游戏格式　骷髅战士、骷髅弓手上限各 +%d|
|[召唤物伤害](../game/items/items.gd)<br>minion_dmg|属性|游戏格式　+%d%% 召唤物伤害<br>相关词缀　jewel_minion_t1、jewel_minion_t2、jewel_minion_t3、jewel_minion_t4、jewel_minion_t5、minion_dmg_t1、minion_dmg_t2、minion_dmg_t3、minion_dmg_t4、minion_dmg_t5|
|[召唤物吸血](../game/items/items.gd)<br>minion_leech|属性|游戏格式　召唤物打中回 %d%% 伤害的生命<br>相关词缀　minion_leech_t2、minion_leech_t3、minion_leech_t4、minion_leech_t5|
|[召唤物生命](../game/items/items.gd)<br>minion_life|属性|游戏格式　+%d%% 召唤物生命<br>相关词缀　minion_life_t1、minion_life_t2、minion_life_t3、minion_life_t4、minion_life_t5|
|[召唤物攻击速度](../game/items/items.gd)<br>minion_speed|属性|游戏格式　+%d%% 召唤物攻击速度<br>相关词缀　minion_speed_t1、minion_speed_t2、minion_speed_t3、minion_speed_t4、minion_speed_t5|
|[移动速度](../game/items/items.gd)<br>move_speed|属性|游戏格式　+%d%% 移动速度<br>相关词缀　move_speed_t1、move_speed_t2、move_speed_t3|
|[物理伤害](../game/items/items.gd)<br>phys_flat|hit|游戏格式　+%d 物理伤害<br>相关词缀　phys_flat_t1、phys_flat_t2、phys_flat_t3、phys_flat_t4、phys_flat_t5|
|[增强伤害](../game/items/items.gd)<br>phys_pct|属性|游戏格式　+%d%% 增强伤害<br>相关词缀　phys_pct_t1、phys_pct_t2、phys_pct_t3、phys_pct_t4、phys_pct_t5|
|[毒素伤害](../game/items/items.gd)<br>poison_dmg|hit|游戏格式　+%d 毒素伤害（3 秒）<br>相关词缀　poison_dmg_t1、poison_dmg_t2、poison_dmg_t3、poison_dmg_t4、poison_dmg_t5|
|[投射伤害](../game/items/items.gd)<br>proj_dmg|属性|游戏格式　+%d%% 投射技能伤害<br>相关词缀　proj_dmg_t1、proj_dmg_t2、proj_dmg_t3、proj_dmg_t4、proj_dmg_t5|
|[穿透](../game/items/items.gd)<br>proj_pierce|属性|游戏格式　投射技能多穿透 %d 个敌人<br>相关词缀　proj_pierce_t1、proj_pierce_t2、proj_pierce_t3|
|[法力回复](../game/items/items.gd)<br>regen_pct|属性|游戏格式　+%d%% 法力回复|
|[全抗性](../game/items/items.gd)<br>res_all|属性|游戏格式　+%d%% 全抗性<br>相关词缀　res_all_t2、res_all_t3|
|[冰冷抗性](../game/items/items.gd)<br>res_cold|属性|游戏格式　+%d%% 冰冷抗性<br>相关词缀　res_cold_t1、res_cold_t2、res_cold_t3|
|[火焰抗性](../game/items/items.gd)<br>res_fire|属性|游戏格式　+%d%% 火焰抗性<br>相关词缀　res_fire_t1、res_fire_t2、res_fire_t3|
|[闪电抗性](../game/items/items.gd)<br>res_light|属性|游戏格式　+%d%% 闪电抗性<br>相关词缀　res_light_t1、res_light_t2、res_light_t3|
|[毒素抗性](../game/items/items.gd)<br>res_poison|属性|游戏格式　+%d%% 毒素抗性<br>相关词缀　res_poison_t1、res_poison_t2、res_poison_t3|
|[怒气上限](../game/items/items.gd)<br>resource_max|属性|游戏格式　+%d 怒气上限<br>相关词缀　resource_max_t1、resource_max_t2、resource_max_t3、resource_max_t4、resource_max_t5|
|[击中获得怒气](../game/items/items.gd)<br>resource_on_hit|属性|游戏格式　击中获得 %d 怒气<br>相关词缀　resource_on_hit_t1、resource_on_hit_t2、resource_on_hit_t3、resource_on_hit_t4、resource_on_hit_t5|
|[怒气回复](../game/items/items.gd)<br>resource_regen|属性|游戏格式　+%d 怒气回复<br>相关词缀　resource_regen_t1、resource_regen_t2、resource_regen_t3、resource_regen_t4、resource_regen_t5|
|[感电导电](../game/items/items.gd)<br>shock_jumps|属性|游戏格式　感电的敌人多导 %d 个<br>相关词缀　shock_jumps_t1、shock_jumps_t2、shock_jumps_t3|
|[战吼时间](../game/items/items.gd)<br>shout_time|属性|游戏格式　+%d%% 战吼时间<br>相关词缀　shout_time_t1、shout_time_t2、shout_time_t3|
|[技能范围](../game/items/items.gd)<br>skill_area|属性|游戏格式　技能范围 +%d%%<br>相关词缀　skill_area_t1、skill_area_t2、skill_area_t3|
|[法术增强](../game/items/items.gd)<br>spell_dmg|属性|游戏格式　+%d%% 法术增强<br>相关词缀　spell_dmg_t1、spell_dmg_t2、spell_dmg_t3、spell_dmg_t4、spell_dmg_t5、jewel_spell_t1、jewel_spell_t2、jewel_spell_t3、jewel_spell_t4、jewel_spell_t5|
|[法术伤害](../game/items/items.gd)<br>spell_flat|hit|游戏格式　+%d 法术伤害<br>相关词缀　spell_flat_t1、spell_flat_t2、spell_flat_t3、spell_flat_t4、spell_flat_t5|

## 装备特效

|名称 / ID|分类|规则与参数|
|---|---|---|
|[溺亡弓手的指骨](../game/items/items.gd)<br>archer_pierce_slow|效果标识|说明　骷髅弓手的箭多穿透一个敌人，射中让敌人减速<br>条件或等级读取　game/actors/allies/minion.gd 第 299 行|
|[碎骨者](../game/items/items.gd)<br>bash_knockback_collision|效果标识|说明　重击击退的敌人撞墙时受到伤害<br>条件或等级读取　game/combat/knock_slam.gd 第 89 行|
|[雷霆](../game/items/items.gd)<br>bash_lightning_strike|效果标识|说明　重击召唤落雷<br>事件 melee　game/actors/player/player_triggers.gd 第 21 行|
|[铁壁](../game/items/items.gd)<br>block_gain_rage|效果标识|说明　格挡时获得怒气<br>事件 block　game/actors/player/player_triggers.gd 第 29 行|
|[墓守之盾](../game/items/items.gd)<br>block_retaliate|效果标识|说明　格挡时反击周围敌人<br>事件 block　game/actors/player/player_triggers.gd 第 30 行|
|[余烬魔杖](../game/items/items.gd)<br>bolt_ignite|效果标识|说明　魔弹打中时点燃 1 层<br>事件 bolt_hit　game/actors/player/skills/mage/magic_bolt.gd 第 62 行|
|[骨语者](../game/items/items.gd)<br>bone_echo|效果标识|说明　骨矛出手时 25% 几率紧跟着再射一根<br>事件 spear_cast　game/actors/player/skills/necro/bone_spear.gd 第 73 行|
|[万骨长袍](../game/items/items.gd)<br>bone_robe|效果标识|说明　骷髅战士、骷髅弓手的上限各多一只<br>条件或等级读取　game/actors/player/skills/necro/raise.gd 第 81 行|
|[溃疮手套](../game/items/items.gd)<br>burn_spread|效果标识|说明　燃烧的敌人死时，把燃烧传给附近的一个敌人<br>事件 burn_death　game/actors/player/player_triggers.gd 第 38 行|
|[千面之镜](../game/items/items.gd)<br>chain_decoy|效果标识|说明　连锁闪电跳到最后一个敌人时留下一个假身，几秒里每秒电一下身边的敌人<br>事件 chain_end　game/actors/player/skills/mage/chain_lightning.gd 第 99 行|
|[雷行者](../game/items/items.gd)<br>chain_rapid|效果标识|说明　连锁闪电的法力消耗减半，每第 3 次多射一条<br>事件 rapid　game/actors/player/player_triggers.gd 第 31 行<br>条件或等级读取　game/actors/player/skills/mage/spell.gd 第 50 行<br>条件或等级读取　game/actors/player/skills/mage/spell.gd 第 51 行|
|[凛冬](../game/items/items.gd)<br>chill_longer|效果标识|说明　冰冷的时间 +50%<br>条件或等级读取　game/actors/player/player.gd 第 901 行|
|[炉主的冠冕](../game/items/items.gd)<br>combust_reignite|效果标识|说明　燃尽炸到的敌人重新点燃一层<br>事件 combusted　game/actors/player/skills/mage/combust.gd 第 102 行|
|[腐血骨颅](../game/items/items.gd)<br>corpse_pool|效果标识|说明　尸爆留下一摊腐血，持续伤害站在里面的敌人<br>事件 corpse_burst　game/actors/player/skills/necro/corpse_explosion.gd 第 78 行|
|[风箱手套](../game/items/items.gd)<br>curse_pull|效果标识|说明　挂诅咒时把那一圈的普通敌人往中间吸<br>事件 StringName("curse:" + id)　game/actors/player/skills/necro/curse.gd 第 106 行|
|[炎魔之心](../game/items/items.gd)<br>demon_fireball|效果标识|说明　每第 5 发火球术变成炎魔巨火球：爆炸范围、伤害翻倍，炸到的点燃 3 层<br>事件 fireball_cast　game/actors/player/skills/mage/fireball.gd 第 55 行|
|[冰魔之爪](../game/items/items.gd)<br>demon_spire|效果标识|说明　每第 5 个冰霜法术，天上砸下一根冰魔的冰柱砸向最近的敌人：一圈 2 倍法术伤害的冰冷伤害，冻住 1.5 秒<br>事件 element　game/actors/player/player_triggers.gd 第 14 行|
|[掘墓人的腰绳](../game/items/items.gd)<br>dig_corpse|效果标识|说明　战斗中身边 3 秒没有尸体时，在脚下掘出一具<br>事件 dig_tick　game/actors/player/player_triggers.gd 第 33 行|
|[守锁人](../game/items/items.gd)<br>echo_strike|效果标识|说明　每 6 秒，下一次打中敌人时留下一个回响，0.5 秒后在原地再打一下（伤害一半）<br>条件或等级读取　game/actors/allies/merc.gd 第 184 行<br>条件或等级读取　game/actors/allies/merc.gd 第 185 行<br>条件或等级读取　game/actors/player/player.gd 第 873 行<br>条件或等级读取　game/actors/player/player.gd 第 875 行<br>事件 impact　game/actors/player/player_triggers.gd 第 18 行|
|[流浪者](../game/items/items.gd)<br>elem_ward|效果标识|说明　受到某种元素伤害以后，5 秒里这种抗性 +25%（不超过上限）<br>条件或等级读取　game/actors/allies/merc.gd 第 387 行<br>条件或等级读取　game/actors/allies/merc.gd 第 396 行<br>条件或等级读取　game/actors/player/player.gd 第 433 行<br>事件 element_guard　game/actors/player/player_triggers.gd 第 36 行|
|[深渊之戒](../game/items/items.gd)<br>elite_kill_power|效果标识|说明　打倒精英、冠军、Boss 以后 6 秒里伤害提高 20%<br>事件 nearby_death　game/actors/player/player_triggers.gd 第 24 行|
|[余烬祭司](../game/items/items.gd)<br>ember_kill_mana|效果标识|说明　火焰法术打死一个敌人回 3% 法力（同一下最多算 5 个）<br>事件 fire_kill　game/actors/player/player_triggers.gd 第 39 行|
|[铁砧之锤](../game/items/items.gd)<br>execute_quake|效果标识|说明　处决砍死目标时砸出一圈震波，晕住身边的普通敌人<br>事件 executed　game/actors/player/skills/execute.gd 第 143 行|
|[剑舞者](../game/items/items.gd)<br>frenzy_more|效果标识|说明　狂乱的层数上限 +2，满层时每 2 下朝前放一道剑气（1.5 倍武器伤害，能穿过一排敌人）<br>条件或等级读取　game/actors/player/player.gd 第 602 行<br>事件 frenzy_dance　game/actors/player/skills/frenzy.gd 第 140 行|
|[虚影之刃](../game/items/items.gd)<br>frenzy_phantom|效果标识|说明　狂乱满层时，身后的虚影跟着砍一刀（伤害减半）<br>事件 frenzy_hit　game/actors/player/skills/frenzy.gd 第 139 行|
|[守墓人的冰灯](../game/items/items.gd)<br>frozen_shatter|效果标识|说明　冻住的敌人死时碎开，伤害周围的敌人并让它们冰冷<br>事件 shatter　game/actors/player/player_triggers.gd 第 37 行|
|[full_rage_damage](../game/items/items.gd)<br>full_rage_damage|当前装备表未使用|说明　怒气满时伤害提高<br>条件或等级读取　game/actors/player/player.gd 第 642 行|
|[闸工铁拳](../game/items/items.gd)<br>fury_break_steal|效果标识|说明　怒斩以后护甲归零的那几秒里，生命偷取 +8%<br>条件或等级读取　game/actors/player/player.gd 第 1061 行|
|[灼喉巨斧](../game/items/items.gd)<br>fury_fire_trail|效果标识|说明　怒斩劈过的地上留一道火，怒气花得越多火烧得越久<br>事件 fury_hit　game/actors/player/skills/fury.gd 第 124 行|
|[铁砧之心](../game/items/items.gd)<br>golem_sparks|效果标识|说明　骨魔像捶地时溅出火花伤害身边的敌人，被打碎时炸开<br>条件或等级读取　game/actors/allies/minion.gd 第 250 行<br>条件或等级读取　game/actors/allies/minion.gd 第 533 行|
|[瓦西里的斧](../game/items/items.gd)<br>guide_axe|效果标识|说明　每第 6 次攻击命中，朝敌人甩出一把斧头，穿过路上所有敌人<br>事件 melee　game/actors/player/player_triggers.gd 第 19 行|
|[食腐](../game/items/items.gd)<br>harvest_wide|效果标识|说明　收魂回的法力多一半，尸爆范围大 25%<br>条件或等级读取　game/actors/player/player_triggers.gd 第 163 行<br>条件或等级读取　game/actors/player/skills/necro/corpse_explosion.gd 第 49 行|
|[溺钩](../game/items/items.gd)<br>hook_double|效果标识|说明　链斧勾住普通敌人时，把它身边的一个也拖过来（多一份伤害和怒气）<br>事件 hooked　game/actors/player/skills/chain_axe.gd 第 202 行|
|[喷火者腰带](../game/items/items.gd)<br>jet_walk|效果标识|说明　烈焰喷射喷得更远<br>条件或等级读取　game/actors/player/skills/mage/flame_jet.gd 第 29 行<br>条件或等级读取　game/actors/player/skills/mage/flame_jet.gd 第 70 行|
|[卡缅的钱袋](../game/items/items.gd)<br>kamen_coins|效果标识|说明　法术暴击时迸出一把冰钱，弹到身边最多 4 个敌人：冰冷，受到法术伤害<br>事件 spell_crit　game/actors/player/player_triggers.gd 第 23 行|
|[战神之冠](../game/items/items.gd)<br>kill_auto_warcry|效果标识|说明　击杀时有几率自动战吼（只让周围敌人破甲）<br>事件 kill　game/actors/player/player_triggers.gd 第 27 行|
|[屠夫之刃](../game/items/items.gd)<br>kill_heal|效果标识|说明　击杀时回复生命<br>事件 kill　game/actors/player/player_triggers.gd 第 26 行|
|[堕王之冠](../game/items/items.gd)<br>king_bones|效果标识|说明　每花掉 100 点怒气，身边射出一圈保罗的白骨：穿过敌人，碰到的挨 2 倍武器伤害<br>条件或等级读取　game/actors/player/player.gd 第 553 行|
|[潮汐法球](../game/items/items.gd)<br>lance_freeze|效果标识|说明　冰锥打中冰冷的敌人会把它冻住（精英、Boss 几率低）<br>事件 lance_chill　game/actors/player/skills/mage/ice_lance.gd 第 43 行|
|[晚钟](../game/items/items.gd)<br>late_bell|效果标识|说明　每第 6 次施法敲响一声钟：身边 3 格的敌人晕 1 秒，受到法术伤害<br>事件 element　game/actors/player/player_triggers.gd 第 15 行|
|[风行者](../game/items/items.gd)<br>leap_double_cast|效果标识|说明　跳斩落地后可以立即再跳一次<br>事件 landed　game/actors/player/skills/leap.gd 第 128 行|
|[亡军统帅](../game/items/items.gd)<br>legion_count|效果标识|说明　骷髅战士上限 +1（亡军统帅 3 件）；凑齐 4 件骷髅战士、骷髅弓手上限各 +1<br>条件或等级读取　game/actors/player/skills/necro/raise.gd 第 79 行|
|[断锁者](../game/items/items.gd)<br>lockbreaker|效果标识|说明　打中精英、冠军、Boss 时叠一层裂锁：每层受到的伤害 +3%，最多 10 层，5 秒不打就散<br>事件 melee　game/actors/player/player_triggers.gd 第 20 行|
|[血之女王的指环](../game/items/items.gd)<br>low_life_damage|效果标识|说明　生命低于 30% 时伤害提高<br>条件或等级读取　game/actors/player/player.gd 第 640 行|
|[腐血战带](../game/items/items.gd)<br>low_life_steal|效果标识|说明　生命低于一半时生命偷取翻倍<br>条件或等级读取　game/actors/player/player.gd 第 1063 行|
|[坠火项链](../game/items/items.gd)<br>meteor_big_fire|效果标识|说明　流星落地的火更大、烧得更久<br>条件或等级读取　game/actors/player/skills/mage/meteor.gd 第 64 行|
|[守门人的骨](../game/items/items.gd)<br>minion_rebirth|效果标识|说明　骷髅战士、骷髅弓手被打碎 3 秒后在原地重新站起来（每 4 秒最多一只）<br>条件或等级读取　game/actors/allies/minion.gd 第 536 行|
|[白喉的獠牙](../game/items/items.gd)<br>pack_howl|效果标识|说明　骷髅战士每打中 6 次嚎叫一声：身边的敌人晕眩 0.8 秒并受到伤害<br>条件或等级读取　game/actors/allies/minion.gd 第 209 行|
|[瘟疫之杖](../game/items/items.gd)<br>plague_skull|效果标识|说明　每第 5 个骨系法术或尸爆，放出一颗瘟疫法师的骷髅绿球追最近的敌人：炸开一圈 2.5 倍法术伤害的毒素伤害<br>事件 cast　game/actors/player/player_triggers.gd 第 12 行|
|[狂战之心](../game/items/items.gd)<br>rage_no_decay|效果标识|说明　怒气不会自然衰减<br>条件或等级读取　game/actors/player/player.gd 第 1461 行|
|[无面者](../game/items/items.gd)<br>reanimate_more|效果标识|说明　尸变站起来的骷髅最多 4 只、站得更久<br>条件或等级读取　game/actors/player/skills/necro/curse.gd 第 77 行<br>条件或等级读取　game/actors/player/skills/necro/curse.gd 第 93 行|
|[被献者的名册](../game/items/items.gd)<br>roll_call|效果标识|说明　骷髅倒下时原地涌起一根水柱，冲击身边的敌人<br>条件或等级读取　game/actors/allies/minion.gd 第 538 行|
|[血契念珠](../game/items/items.gd)<br>sacrifice_heal|效果标识|说明　献祭炸开时，回复这只骷髅最大生命 25% 的生命<br>事件 sacrificed　game/actors/player/skills/necro/sacrifice.gd 第 69 行|
|[盐婆的盐勺](../game/items/items.gd)<br>salt_brine|效果标识|说明　击中让敌人冰冷 2 秒；打冰冷的敌人伤害 +15%<br>条件或等级读取　game/actors/player/player.gd 第 645 行|
|[澄心](../game/items/items.gd)<br>shield_more|效果标识|说明　法力护盾每点法力多挡一半<br>条件或等级读取　game/actors/player/player.gd 第 442 行|
|[骸骨王冠](../game/items/items.gd)<br>skel_shield|效果标识|说明　骷髅战士多一只，举着盾：正面受到的伤害减半<br>条件或等级读取　game/actors/allies/minion.gd 第 384 行<br>条件或等级读取　game/actors/player/skills/necro/raise.gd 第 77 行|
|[熔岩之心](../game/items/items.gd)<br>slam_burning_ground|效果标识|说明　地裂留下燃烧的地面<br>事件 slam_hit　game/actors/player/skills/slam.gd 第 87 行|
|[沉城骨杖](../game/items/items.gd)<br>spear_corpse_blast|效果标识|说明　骨矛穿过尸体时把它炸开（按尸爆的一半算）<br>事件 spear_launched　game/actors/player/skills/necro/bone_spear.gd 第 72 行|
|[英魂狂斧](../game/items/items.gd)<br>spirit_frenzy|效果标识|说明　击杀敌人后化成英魂 4 秒：攻击速度 +30%（再杀刷新时间）<br>事件 kill　game/actors/player/player_triggers.gd 第 28 行|
|[灼骨颅](../game/items/items.gd)<br>spirit_split|效果标识|说明　骨灵炸开的范围变大，炸完分出两个小骨灵<br>条件或等级读取　game/actors/player/skills/necro/bone_spirit.gd 第 22 行<br>条件或等级读取　game/actors/player/skills/necro/bone_spirit.gd 第 40 行<br>事件 spirit_burst　game/actors/player/skills/necro/bone_spirit.gd 第 84 行|
|[不屈](../game/items/items.gd)<br>stagger_immune|效果标识|说明　不会被打出硬直<br>条件或等级读取　game/actors/player/player.gd 第 1502 行|
|[门后之星](../game/items/items.gd)<br>star_burst|效果标识|说明　每第 10 个元素法术伤害 ×3，打中时火、冰、电三种状态一起挂上<br>事件 element　game/actors/player/player_triggers.gd 第 16 行|
|[献祭石颅](../game/items/items.gd)<br>stone_rise|效果标识|说明　骷髅战士、骷髅弓手被打碎时化成石像，3 秒后站起来：大一倍、生命翻倍、伤害 +50%（每 4 秒最多一只）<br>条件或等级读取　game/actors/allies/minion.gd 第 535 行|
|[观星者](../game/items/items.gd)<br>storm_jump|效果标识|说明　雷暴的雷云更大，劈中感电的敌人时再跳一下<br>条件或等级读取　game/actors/player/skills/mage/thunderstorm.gd 第 16 行<br>事件 storm_shocked　game/actors/player/skills/mage/thunderstorm.gd 第 75 行<br>条件或等级读取　game/combat/storm_cloud.gd 第 57 行|
|[獠牙骨颅](../game/items/items.gd)<br>teeth_extra|效果标识|说明　骨牙多喷 2 颗，扇形收窄<br>条件或等级读取　game/actors/player/skills/necro/bone_teeth.gd 第 23 行<br>条件或等级读取　game/actors/player/skills/necro/bone_teeth.gd 第 38 行|
|[闸门之靴](../game/items/items.gd)<br>teleport_frost|效果标识|说明　传送落地时炸开一圈寒气，推开身边的敌人并让它们冰冷<br>事件 teleported　game/actors/player/skills/mage/teleport.gd 第 60 行|
|[潮汐之盾](../game/items/items.gd)<br>tide_form|效果标识|说明　生命掉到 35% 以下时化成水 2 秒：不受伤害，冲开身边的敌人并冰冷（冷却 30 秒）<br>条件或等级读取　game/actors/player/player.gd 第 460 行<br>条件或等级读取　game/actors/player/player.gd 第 1259 行|
|[三色法杖](../game/items/items.gd)<br>tri_element|效果标识|说明　换一系施法时，这一招打中的同时挂上另外两系的状态（点燃、冰冷、感电）<br>事件 element　game/actors/player/player_triggers.gd 第 17 行|
|[守陵人的权杖](../game/items/items.gd)<br>turret_three|效果标识|说明　冰晶塔最多 3 座，冰片会穿透<br>条件或等级读取　game/actors/player/skills/mage/ice_turret.gd 第 17 行<br>条件或等级读取　game/actors/player/skills/mage/ice_turret.gd 第 40 行|
|[送葬人](../game/items/items.gd)<br>two_curses|效果标识|说明　一个敌人能同时挂两个诅咒<br>条件或等级读取　game/actors/player/skills/necro/curse.gd 第 53 行<br>条件或等级读取　game/actors/player/skills/necro/curse.gd 第 54 行|
|[守夜人](../game/items/items.gd)<br>watch_kill_mana|效果标识|说明　白骨法术、尸爆打死一个敌人回 3% 法力（同一下最多算 5 个）<br>事件 watch_kill　game/actors/player/player_triggers.gd 第 40 行|
|[风暴之主](../game/items/items.gd)<br>whirlwind_chain_lightning|效果标识|说明　旋风斩期间每 0.5 秒向附近 3 个敌人释放连锁闪电<br>条件或等级读取　game/actors/player/player.gd 第 1192 行<br>事件 whirl_tick　game/actors/player/player_triggers.gd 第 32 行|
|[不眠者护手](../game/items/items.gd)<br>whirlwind_hit_rage|效果标识|说明　旋风斩命中获得怒气<br>事件 melee　game/actors/player/player_triggers.gd 第 22 行|

## 掉落表

|名称 / ID|分类|规则与参数|
|---|---|---|
|[普通怪](../data/items/loot.json)<br>monster|掉落|抽取次数　1<br>类别权重　none 61、gold 22、potion 8、item 6、mats 3<br>品质参数　unique 0%、set 0%、rare 13%、magic 42%|
|[冠军](../data/items/loot.json)<br>champion|掉落|抽取次数　2<br>类别权重　none 46、gold 25、potion 10、item 14、mats 5<br>品质参数　unique 4%、set 6%、rare 30%、magic 51%|
|[精英](../data/items/loot.json)<br>elite|掉落|抽取次数　2<br>类别权重　none 20、gold 25、potion 10、item 35、mats 10<br>保证　item<br>品质参数　unique 0%、set 10%、rare 22%、magic 62%|
|[宝箱](../data/items/loot.json)<br>chest|掉落|抽取次数　2<br>类别权重　none 25、gold 40、potion 10、item 20、mats 5<br>品质参数　unique 4%、set 6%、rare 30%、magic 51%|
|[罐子](../data/items/loot.json)<br>pot|掉落|抽取次数　1<br>类别权重　none 53、gold 30、potion 12、item 2、mats 3<br>品质参数　unique 0%、set 0%、rare 13%、magic 42%|
|[遗物](../data/items/loot.json)<br>relic|掉落|抽取次数　3<br>类别权重　gold 30、potion 5、item 50、mats 15<br>保证　item<br>品质参数　unique 0%、set 10%、rare 22%、magic 62%|
|[溺钩](../data/items/loot.json)<br>boss_drown_hook|掉落|抽取次数　5<br>类别权重　gold 20、item 65、mats 15<br>保证　rare_item<br>品质参数　unique 12%、set 12.5%、rare 100%、magic 0%<br>专属逐件 8%　溺钩 / u_drownhook<br>偏好逐件 4%　潮汐法球 / u_tide_orb、沉城骨杖 / u_sunken_wand|
|[铁颚](../data/items/loot.json)<br>boss_iron_jaw|掉落|抽取次数　5<br>类别权重　gold 20、item 65、mats 15<br>保证　rare_item<br>品质参数　unique 12%、set 12.5%、rare 100%、magic 0%<br>专属逐件 8%　闸门之靴 / u_sluice_boots<br>偏好逐件 4%　闸工铁拳 / u_sluice_fists、溺亡弓手的指骨 / u_drowned_knuckle|
|[骸骨君王](../data/items/loot.json)<br>boss_bone_king|掉落|抽取次数　7<br>类别权重　gold 20、item 65、mats 15<br>保证　rare_item<br>品质参数　unique 12%、set 12.5%、rare 100%、magic 0%<br>专属逐件 8%　骸骨王冠 / u_boneking_crown<br>偏好逐件 4%　风行者 / u_windwalker、守陵人的权杖 / u_warden_scepter<br>难度材料　骨钥碎片 / key_frag_bone 33%|
|[灼喉](../data/items/loot.json)<br>boss_burn_throat|掉落|抽取次数　5<br>类别权重　gold 20、item 65、mats 15<br>保证　rare_item<br>品质参数　unique 12%、set 12.5%、rare 100%、magic 0%<br>专属逐件 8%　灼喉巨斧 / u_throat_axe<br>偏好逐件 4%　喷火者腰带 / u_flamer_belt、灼骨颅 / u_scorch_skull|
|[铁砧](../data/items/loot.json)<br>boss_anvil_boss|掉落|抽取次数　5<br>类别权重　gold 20、item 65、mats 15<br>保证　rare_item<br>品质参数　unique 12%、set 12.5%、rare 100%、magic 0%<br>专属逐件 8%　铁砧之心 / u_anvil_heart<br>偏好逐件 4%　铁砧之锤 / u_anvil_hammer、坠火项链 / u_meteor_amulet|
|[熔炉之主](../data/items/loot.json)<br>boss_furnace_lord|掉落|抽取次数　7<br>类别权重　gold 20、item 65、mats 15<br>保证　rare_item<br>品质参数　unique 12%、set 12.5%、rare 100%、magic 0%<br>专属逐件 8%　炉主的冠冕 / u_furnace_crown<br>偏好逐件 4%　不眠者护手 / u_sleepless、风箱手套 / u_bellows_gloves<br>难度材料　炉钥碎片 / key_frag_fire 33%|
|[千面](../data/items/loot.json)<br>boss_thousand_face|掉落|抽取次数　5<br>类别权重　gold 20、item 65、mats 15<br>保证　rare_item<br>品质参数　unique 12%、set 12.5%、rare 100%、magic 0%<br>专属逐件 8%　千面之镜 / u_mirror_orb<br>偏好逐件 4%　虚影之刃 / u_phantom_blade、无面者 / u_faceless|
|[暗黑之神](../data/items/loot.json)<br>boss_dark_god|掉落|抽取次数　9<br>类别权重　gold 20、item 65、mats 15<br>保证　rare_item<br>品质参数　unique 12%、set 12.5%、rare 100%、magic 0%<br>专属逐件 8%　深渊之戒 / u_abyss_ring<br>偏好逐件 4%　三色法杖 / u_tri_staff、万骨长袍 / u_bone_robe<br>难度材料　门钥碎片 / key_frag_gate 33%|
|[獠牙](../data/items/loot.json)<br>boss_tusk|掉落|抽取次数　5<br>类别权重　gold 20、item 65、mats 15<br>保证　rare_item<br>品质参数　unique 12%、set 12.5%、rare 100%、magic 0%<br>专属逐件 8%　獠牙骨颅 / u_tusk_skull<br>偏好逐件 4%　屠夫之刃 / u_butcher、余烬魔杖 / u_ember_wand|
|[掘墓人](../data/items/loot.json)<br>boss_gravedigger|掉落|抽取次数　5<br>类别权重　gold 20、item 65、mats 15<br>保证　rare_item<br>品质参数　unique 12%、set 12.5%、rare 100%、magic 0%<br>专属逐件 8%　守墓人的冰灯 / u_warden_lamp<br>偏好逐件 4%　碎骨者 / u_bonecrusher、掘墓人的腰绳 / u_digger_cord|
|[溃腐之母](../data/items/loot.json)<br>boss_rot_mother|掉落|抽取次数　5<br>类别权重　gold 20、item 65、mats 15<br>保证　rare_item<br>品质参数　unique 12%、set 12.5%、rare 100%、magic 0%<br>专属逐件 8%　腐血战带 / u_rotblood_belt<br>偏好逐件 4%　腐血骨颅 / u_rotblood_skull、溃疮手套 / u_festering_gloves|
|[血之女王](../data/items/loot.json)<br>boss_blood_queen|掉落|抽取次数　7<br>类别权重　gold 15、item 70、mats 15<br>保证　rare_item<br>品质参数　unique 12%、set 12.5%、rare 100%、magic 0%<br>专属逐件 8%　血之女王的指环 / u_queenring<br>偏好逐件 4%　墓守之盾 / u_tombward、血契念珠 / u_bloodpact_beads<br>难度材料　血钥碎片 / key_frag_blood 33%|
|[材料](../data/items/loot.json)<br>mats|掉落|抽取次数　1<br>类别权重　rune_low 40、gem_chipped 40、essence 20<br>品质参数　unique 0%、set 0%、rare 13%、magic 42%|
|[血之女王](../data/items/loot.json)<br>echo_blood_queen|回响|抽取次数　7<br>类别权重　gold 25、item 55、mats 20<br>保证　rare_item<br>品质参数　unique 12%、set 12.5%、rare 100%、magic 0%<br>套装追加　守锁人的血冠 / s_lock_crown 50%<br>材料追加　血钥碎片 / key_frag_blood 50%、血之回响之心 / key_heart_blood 50%、传奇精华 / ess_legend 50%|
|[骸骨君王](../data/items/loot.json)<br>echo_bone_king|回响|抽取次数　7<br>类别权重　gold 25、item 55、mats 20<br>保证　rare_item<br>品质参数　unique 12%、set 12.5%、rare 100%、magic 0%<br>套装追加　守锁人的骨甲 / s_lock_mail 50%<br>材料追加　骨钥碎片 / key_frag_bone 50%、骨之回响之心 / key_heart_bone 50%、传奇精华 / ess_legend 50%|
|[熔炉之主](../data/items/loot.json)<br>echo_furnace_lord|回响|抽取次数　7<br>类别权重　gold 25、item 55、mats 20<br>保证　rare_item<br>品质参数　unique 12%、set 12.5%、rare 100%、magic 0%<br>套装追加　守锁人的炉手 / s_lock_grip 50%<br>材料追加　炉钥碎片 / key_frag_fire 50%、炉之回响之心 / key_heart_fire 50%、传奇精华 / ess_legend 50%|
|[千面](../data/items/loot.json)<br>echo_thousand_face|回响|抽取次数　7<br>类别权重　gold 25、item 55、mats 20<br>保证　rare_item<br>品质参数　unique 12%、set 12.5%、rare 100%、magic 0%<br>套装追加　守锁人的门靴 / s_lock_boots 50%<br>材料追加　门钥碎片 / key_frag_gate 50%、门之回响之心 / key_heart_gate 50%、传奇精华 / ess_legend 50%|
|[暗黑之神](../data/items/loot.json)<br>echo_dark_god|回响|抽取次数　9<br>类别权重　gold 25、item 55、mats 20<br>保证　rare_item<br>品质参数　unique 12%、set 12.5%、rare 100%、magic 0%<br>专属逐件 50%　断锁者 / u_lockbreaker、门后之星 / u_beyond_star、守门人的骨 / u_gatekeeper_bone<br>材料追加　传奇精华 / ess_legend 100%|
|[盐婆](../data/items/loot.json)<br>boss_salt_hag|掉落|抽取次数　5<br>类别权重　gold 20、item 65、mats 15<br>保证　rare_item<br>品质参数　unique 12%、set 12.5%、rare 100%、magic 0%<br>专属逐件 8%　盐婆的盐勺 / u_salt_ladle<br>偏好逐件 4%　盐晶法球 / u_brine_orb、腌过的骨颅 / u_pickled_skull|
|[报潮人埃里克](../data/items/loot.json)<br>boss_tide_caller|掉落|抽取次数　5<br>类别权重　gold 20、item 65、mats 15<br>保证　rare_item<br>品质参数　unique 12%、set 12.5%、rare 100%、magic 0%<br>专属逐件 8%　晚钟 / u_late_bell<br>偏好逐件 4%　醉步护手 / u_drunk_grip、报潮人的蓝外套 / u_blue_coat|
|[潮主奥德温](../data/items/loot.json)<br>boss_tide_lord|掉落|抽取次数　9<br>类别权重　gold 20、item 65、mats 15<br>保证　rare_item<br>品质参数　unique 12%、set 12.5%、rare 100%、magic 0%<br>专属逐件 8%　被献者的名册 / u_roll_of_names<br>偏好逐件 4%　城主的长剑 / u_lord_blade、潮主的戒指 / u_tide_ring|
|[卡缅](../data/items/loot.json)<br>boss_kamen|掉落|抽取次数　5<br>类别权重　gold 20、item 65、mats 15<br>保证　rare_item<br>品质参数　unique 12%、set 12.5%、rare 100%、magic 0%<br>专属逐件 8%　卡缅的钱袋 / u_kamen_purse<br>偏好逐件 4%　商队的秤砣 / u_caravan_weight、账房先生的皮袄 / u_clerk_coat|
|[白喉](../data/items/loot.json)<br>boss_whitethroat|掉落|抽取次数　5<br>类别权重　gold 20、item 65、mats 15<br>保证　rare_item<br>品质参数　unique 12%、set 12.5%、rare 100%、magic 0%<br>专属逐件 8%　白喉的獠牙 / u_whitethroat_fang<br>偏好逐件 4%　狼皮护手 / u_wolf_grip、狼道的火把 / u_wolf_torch|
|[向导瓦西里](../data/items/loot.json)<br>boss_vasily|掉落|抽取次数　9<br>类别权重　gold 20、item 65、mats 15<br>保证　rare_item<br>品质参数　unique 12%、set 12.5%、rare 100%、magic 0%<br>专属逐件 8%　瓦西里的斧 / u_vasily_axe<br>偏好逐件 4%　向导的灯 / u_guide_lamp、向导的背绳 / u_carry_rope|
|[火焰恶魔](../data/items/loot.json)<br>boss_fire_demon|掉落|抽取次数　5<br>类别权重　gold 20、item 65、mats 15<br>保证　rare_item<br>品质参数　unique 12%、set 12.5%、rare 100%、magic 0%<br>专属逐件 8%　炎魔之心 / u_ember_heart|
|[水魔王](../data/items/loot.json)<br>boss_water_lord|掉落|抽取次数　5<br>类别权重　gold 20、item 65、mats 15<br>保证　rare_item<br>品质参数　unique 12%、set 12.5%、rare 100%、magic 0%<br>专属逐件 8%　潮汐之盾 / u_tide_shield|
|[古代狂战士](../data/items/loot.json)<br>boss_ancient_berserker|掉落|抽取次数　5<br>类别权重　gold 20、item 65、mats 15<br>保证　rare_item<br>品质参数　unique 12%、set 12.5%、rare 100%、magic 0%<br>专属逐件 8%　英魂狂斧 / u_spirit_axe|
|[邪恶术士](../data/items/loot.json)<br>boss_evil_warlock|掉落|抽取次数　5<br>类别权重　gold 20、item 65、mats 15<br>保证　rare_item<br>品质参数　unique 12%、set 12.5%、rare 100%、magic 0%<br>专属逐件 8%　献祭石颅 / u_altar_skull|
|[冰魔](../data/items/loot.json)<br>boss_ice_demon|掉落|抽取次数　5<br>类别权重　gold 20、item 65、mats 15<br>保证　rare_item<br>品质参数　unique 12%、set 12.5%、rare 100%、magic 0%<br>专属逐件 8%　冰魔之爪 / u_ice_claw|
|[瘟疫法师](../data/items/loot.json)<br>boss_plague_mage|掉落|抽取次数　5<br>类别权重　gold 20、item 65、mats 15<br>保证　rare_item<br>品质参数　unique 12%、set 12.5%、rare 100%、magic 0%<br>专属逐件 8%　瘟疫之杖 / u_plague_wand|
|[堕落的国王保罗](../data/items/loot.json)<br>boss_fallen_king|掉落|抽取次数　5<br>类别权重　gold 20、item 65、mats 15<br>保证　rare_item<br>品质参数　unique 12%、set 12.5%、rare 100%、magic 0%<br>专属逐件 8%　堕王之冠 / u_fallen_crown|

## 任务

|名称 / ID|分类|规则与参数|
|---|---|---|
|[荒野里的哭声](../game/quests/quest_defs.gd)<br>tusk|主线 01|目标　击杀「獠牙」，找到贝拉的丈夫<br>地点　獠牙巢穴<br>发布 → 交付　莉娅 / lia → 贝拉 / bella<br>条件　击杀 獠牙 / tusk ×1、物品 丹的婚戒 / ring ×1<br>奖励　300 金币、200 经验、至少魔法品质武器|
|[不安的亡者](../game/quests/quest_defs.gd)<br>gravedigger|主线 02|目标　击杀「掘墓人」，取回它身上的钥匙串<br>地点　掘墓人墓园<br>发布 → 交付　格雷戈 / gregor → 格雷戈 / gregor<br>条件　击杀 掘墓人 / gravedigger ×1、物品 奥德的钥匙串 / keys ×1<br>奖励　300 金币、200 经验、烬和霆|
|[炼金师的笔记](../game/quests/quest_defs.gd)<br>notes|主线 03|目标　在密室里找到艾琳的笔记<br>地点　地下墓穴 第 3 层<br>发布 → 交付　艾琳 / eileen → 艾琳 / eileen<br>条件　物品 艾琳的笔记 / notes ×1<br>奖励　开放全部炼金配方与打孔引导|
|[破碎的圣徽](../game/quests/quest_defs.gd)<br>sigil|主线 04|目标　从圣徽护卫身上收集圣徽碎片<br>地点　修道院 第 1 层、修道院 第 2 层<br>发布 → 交付　莉娅 / lia → 无指定 NPC<br>条件　物品 圣徽碎片 / sigil ×3<br>奖励　永久全抗 +10|
|[血之女王](../game/quests/quest_defs.gd)<br>queen|主线 05|目标　击败血之女王<br>地点　圣堂<br>发布 → 交付　无指定 NPC → 无指定 NPC<br>条件　击杀 血之女王 / blood_queen ×1<br>奖励　技能点 +1|
|[夜里的敲船声](../game/quests/quest_defs.gd)<br>boat_knock|主线 06|目标　击杀「溺钩」，带回渡口的铜铃<br>地点　溺钩泥沟<br>发布 → 交付　奥莎 / osha → 奥莎 / osha<br>条件　击杀 溺钩 / drown_hook ×1、物品 渡口的铜铃 / ferry_bell ×1<br>奖励　经验单位 50、金币单位 40、武器 1|
|[老闸工](../game/quests/quest_defs.gd)<br>old_keeper|主线 07|目标　击杀「铁颚」，拿到闸钥匙<br>地点　旧闸房<br>发布 → 交付　贝恩 / bain → 贝恩 / bain<br>条件　击杀 铁颚 / iron_jaw ×1、物品 闸钥匙 / sluice_key ×1<br>奖励　技能点 1|
|[放水](../game/quests/quest_defs.gd)<br>open_sluices|主线 08|目标　打开这里的水闸（有精英守着）<br>地点　旧闸房、运河区、王城水道<br>发布 → 交付　贝恩 / bain → 奥莎 / osha<br>条件　计数 开启水闸 / sluice ×3<br>奖励　永久全抗 10|
|[盖着王印的手令](../game/quests/quest_defs.gd)<br>royal_writ|主线 09|目标　在内城的王室档案室里，找到打开骨门的线索<br>地点　内城<br>发布 → 交付　奥莎 / osha → 贝恩 / bain<br>条件　物品 开闸手令 / royal_writ ×1<br>奖励　任务物 王印|
|[骸骨君王](../game/quests/quest_defs.gd)<br>bone_king|主线 10|目标　穿过骨门，击败骸骨君王<br>地点　王宫、骨之圣所<br>发布 → 交付　奥莎 / osha → 无指定 NPC<br>条件　击杀 骸骨君王 / bone_king ×1<br>奖励　技能点 1|
|[断了的吊索](../game/quests/quest_defs.gd)<br>broken_cable|主线 11|目标　击杀「灼喉」，带回吊索的铁钩<br>地点　灼喉裂谷<br>发布 → 交付　赫尔达 / helda → 赫尔达 / helda<br>条件　击杀 灼喉 / burn_throat ×1、物品 吊索的铁钩 / cable_hook ×1<br>奖励　经验单位 125、金币单位 80、武器 1|
|[一面墙的名牌](../game/quests/quest_defs.gd)<br>tag_wall|主线 12|目标　在矿道深处，找到失踪的矿工<br>地点　旧矿道<br>发布 → 交付　赫尔达 / helda → 赫尔达 / helda<br>条件　物品 铜名牌 / copper_tag ×1<br>奖励　永久全抗 10|
|[铸造厂的监工](../game/quests/quest_defs.gd)<br>anvil_foreman|主线 13|目标　击杀「铁砧」，拿到炉门的钥匙<br>地点　铸造厂外场<br>发布 → 交付　老布伦 / brun → 赫尔达 / helda<br>条件　击杀 铁砧 / anvil_boss ×1、物品 炉门的钥匙 / furnace_key ×1<br>奖励　技能点 1|
|[抽签日](../game/quests/quest_defs.gd)<br>lot_day|主线 14|目标　打开这里的三道风门（有精英守着）<br>地点　铸造大厅<br>发布 → 交付　赫尔达 / helda → 塔克 / tuck<br>条件　计数 开启风门 / damper ×3<br>奖励　永久生命基值 20|
|[熔炉之主](../game/quests/quest_defs.gd)<br>furnace_lord|主线 15|目标　打开炉门，击败熔炉之主<br>地点　炉心、火之圣所<br>发布 → 交付　赫尔达 / helda → 无指定 NPC<br>条件　击杀 熔炉之主 / furnace_lord ×1<br>奖励　技能点 1|
|[不见了的守门人](../game/quests/quest_defs.gd)<br>lost_watchers|主线 16|目标　击杀「千面」，带回守门人的徽章<br>地点　古战场<br>发布 → 交付　瑟恩 / sern → 瑟恩 / sern<br>条件　击杀 千面 / thousand_face ×1、物品 守门人的徽章 / watcher_badge ×1<br>奖励　经验单位 300、金币单位 150、武器 1|
|[三块碑文](../game/quests/quest_defs.gd)<br>three_steles|主线 17|目标　读完回廊里的三块碑文<br>地点　低语回廊<br>发布 → 交付　瑟恩 / sern → 莉娅 / lia<br>条件　计数 阅读碑文 / stele ×3<br>奖励　永久全抗 10|
|[第四重封印](../game/quests/quest_defs.gd)<br>fourth_seal|主线 18|目标　去找瑟恩<br>地点　望门堡<br>发布 → 交付　莉娅 / lia → 瑟恩 / sern<br>条件　标记 truth ×1<br>奖励　技能点 1|
|[走进去](../game/quests/quest_defs.gd)<br>walk_in|主线 19|目标　走进门里，击败暗黑之神<br>地点　门前、门里<br>发布 → 交付　瑟恩 / sern → 无指定 NPC<br>条件　击杀 暗黑之神 / dark_god ×1<br>奖励　技能点 1|
|[上岸](../game/quests/quest_defs.gd)<br>landing|主线 20|目标　从礁石滩上岸，走到通往屋脊巷的石阶<br>地点　礁石滩<br>发布 → 交付　无指定 NPC → 哈康 / hakon<br>条件　标记 landed ×1<br>奖励　金币单位 500|
|[名册](../game/quests/quest_defs.gd)<br>the_roll|主线 21|目标　拿到献祭名单和城主的名册<br>地点　栈桥码头、渔市<br>发布 → 交付　哈康 / hakon → 哈康 / hakon<br>条件　物品 献祭名单 / lot_list ×1、物品 城主的名册 / tide_roll ×1<br>奖励　金币单位 800|
|[盐婆](../game/quests/quest_defs.gd)<br>salt_hag|主线 22|目标　在盐场打败盐婆<br>地点　盐场<br>发布 → 交付　老萨格 / sag → 哈康 / hakon<br>条件　击杀 盐婆 / salt_hag ×1<br>奖励　金币单位 1000|
|[钟晚了](../game/quests/quest_defs.gd)<br>late_bell|主线 23|目标　穿过下城水巷，在潮钟楼打败报潮人，带回钟锤<br>地点　下城水巷、潮钟楼<br>发布 → 交付　哈康 / hakon → 哈康 / hakon<br>条件　击杀 报潮人埃里克 / tide_caller ×1、物品 报潮人的钟锤 / bell_clapper ×1<br>奖励　金币单位 1200|
|[被带走的人](../game/quests/quest_defs.gd)<br>taken_ones|主线 24|目标　穿过沉船墓地，走到献祭长堤的尽头；路上木桩上的人，潮来之前解开<br>地点　沉船墓地、献祭长堤<br>发布 → 交付　娜妲 / nada → 哈康 / hakon<br>条件　标记 causeway_end ×1<br>奖励　金币单位 1400|
|[更老的城](../game/quests/quest_defs.gd)<br>older_city|主线 25|目标　去海床老城看那块老名碑，再进城主府，找到书房里的暗格<br>地点　海床老城、城主府 一楼、城主府 二楼、城主府 三楼<br>发布 → 交付　哈康 / hakon → 补网的女人 / mira<br>条件　标记 old_stele ×1、物品 补网的梭子 / shuttle ×1<br>奖励　金币单位 1600|
|[退潮](../game/quests/quest_defs.gd)<br>ebb|主线 26|目标　跟米拉去长堤尽头的潮汐祭台，打败潮主<br>地点　潮汐祭台<br>发布 → 交付　补网的女人 / mira → 无指定 NPC<br>条件　击杀 潮主奥德温 / tide_lord ×1<br>奖励　技能点 1|
|[上山](../game/quests/quest_defs.gd)<br>uphill|主线 27|目标　顶着风雪走过雪线，到炉边驿<br>地点　雪线<br>发布 → 交付　无指定 NPC → 叶菲姆 / yefim<br>条件　标记 uphill ×1<br>奖励　金币单位 500|
|[火种](../game/quests/quest_defs.gd)<br>embers|主线 28|目标　夺回老萨韦利的窑火（取火人头目的灯笼里）<br>地点　炭窑坡、冻河磨坊<br>发布 → 交付　叶菲姆 / yefim → 老萨韦利 / savely<br>条件　物品 老萨韦利的窑火 / kiln_fire ×1<br>奖励　金币单位 800|
|[商队的账](../game/quests/quest_defs.gd)<br>the_ledger|主线 29|目标　在冻湖打败卡缅，拿回商队的账本<br>地点　冻湖<br>发布 → 交付　费多尔 / fyodor → 叶菲姆 / yefim<br>条件　击杀 卡缅 / kamen ×1、物品 商队的账本 / caravan_ledger ×1<br>奖励　金币单位 1000|
|[狼道](../game/quests/quest_defs.gd)<br>wolf_pass|主线 30|目标　在狼道打败狼王白喉<br>地点　狼道<br>发布 → 交付　马特维 / matvey → 马特维 / matvey<br>条件　击杀 白喉 / whitethroat ×1<br>奖励　金币单位 1000|
|[猎人小屋](../game/quests/quest_defs.gd)<br>hunter_cabin|主线 31|目标　在风口找到马特维的猎人小屋，带一根柴回去给叶菲姆<br>地点　风口<br>发布 → 交付　马特维 / matvey → 叶菲姆 / yefim<br>条件　物品 一根柴 / cabin_firewood ×1<br>奖励　金币单位 1200|
|[窗口](../game/quests/quest_defs.gd)<br>the_window|主线 32|目标　过冰瀑栈道、半山雪坳，到避风屋的窗口看一眼<br>地点　冰瀑栈道、半山雪坳<br>发布 → 交付　叶菲姆 / yefim → 守火塘的男人 / grisha<br>条件　标记 shelter_window ×1<br>奖励　金币单位 1400|
|[天亮](../game/quests/quest_defs.gd)<br>the_dawn|主线 33|目标　跟格里沙上山，在避风屋打败向导<br>地点　避风屋<br>发布 → 交付　守火塘的男人 / grisha → 无指定 NPC<br>条件　击杀 向导瓦西里 / vasily ×1<br>奖励　金币单位 2000|
|[走失的学徒](../game/quests/quest_defs.gd)<br>apprentice|支线 01|目标　找到被关起来的提姆，砸开笼子<br>地点　小鬼地洞<br>发布 → 交付　玛拉 / mara → 玛拉 / mara<br>条件　标记 apprentice ×1<br>奖励　折扣百分比 10<br>主线阶段门槛　0|
|[盗墓贼的账本](../game/quests/quest_defs.gd)<br>ledger|支线 02|目标　找到盗墓贼的尸体，拿回他的账本<br>地点　盗墓贼地道<br>发布 → 交付　老霍布 / hob → 老霍布 / hob<br>条件　物品 盗墓贼的账本 / ledger ×1<br>奖励　经验单位 8、金币单位 20<br>主线阶段门槛　1|
|[老兵的誓言](../game/quests/quest_defs.gd)<br>oath|支线 03|目标　找到沃伦队长的遗骨，带回他的佩剑<br>地点　古老陵墓 第 1 层<br>发布 → 交付　格雷戈 / gregor → 格雷戈 / gregor<br>条件　物品 沃伦队长的佩剑 / oath_sword ×1<br>奖励　暗金 誓约之剑<br>主线阶段门槛　1|
|[第一个逃走的修女](../game/quests/quest_defs.gd)<br>nun|支线 04|目标　找到安娜修女<br>地点　沉没礼拜堂<br>发布 → 交付　莉娅 / lia → 莉娅 / lia<br>条件　标记 血誓修女 / nun ×1<br>奖励　永久生命基值 20<br>主线阶段门槛　2|
|[清剿蝙蝠窝](../game/quests/quest_defs.gd)<br>bats|支线 05|目标　清光深坑最底层的怪<br>地点　蝙蝠深坑 第 2 层<br>发布 → 交付　布兰 / bran → 布兰 / bran<br>条件　标记 bats ×1<br>奖励　技能点 1<br>主线阶段门槛　2|
|[沉默的钟](../game/quests/quest_defs.gd)<br>bell|支线 06|目标　爬到钟楼顶层，敲响修道院的钟<br>地点　废弃钟楼 第 3 层<br>发布 → 交付　洛温 / rowan → 洛温 / rowan<br>条件　标记 bell ×1<br>奖励　永久全抗 5<br>主线阶段门槛　3|
|[塞拉菲娜的日记](../game/quests/quest_defs.gd)<br>diary|收集链 07|目标　找回塞拉菲娜日记的每一页<br>地点　沉没礼拜堂、古老陵墓 第 2 层、废弃钟楼 第 3 层、修道院 第 2 层<br>交付方式　莉娅 / lia<br>条件　物品 塞拉菲娜的日记 / diary ×4<br>奖励　暗金 银誓念珠<br>日记第 1 页　沉没礼拜堂（安娜修女身上）<br>日记第 2 页　古老陵墓第 2 层（盗墓贼没撬开的石棺）<br>日记第 3 页　废弃钟楼顶层（敲钟以后）<br>日记第 4 页　修道院第 2 层（一条支路尽头）|
|[职业长线](../game/quests/quest_defs.gd)<br>relic|收集链 08|目标　按职业替换，见职业遗物<br>地点　修道院外庭、运河区、熔渣海、古战场<br>发布 → 交付　无指定 NPC → 无指定 NPC<br>条件　计数 职业遗物进度 / relic ×4<br>奖励　见职业遗物链|
|[最后一箱货](../game/quests/quest_defs.gd)<br>last_cargo|支线 09|目标　找到萨尔家沉船上的货箱<br>地点　沉船墓场<br>发布 → 交付　萨尔 / sal → 萨尔 / sal<br>条件　物品 萨尔家的旧箱子 / family_box ×1<br>奖励　折扣百分比 10、经验单位 75、金币单位 75、商人 萨尔<br>主线阶段门槛　5|
|[冰窖里的孩子](../game/quests/quest_defs.gd)<br>ice_child|支线 10|目标　找到小鳔，把他从冰里弄出来<br>地点　渔王冰窖<br>发布 → 交付　琳 / lin → 琳 / lin<br>条件　标记 biao ×1<br>奖励　永久生命基值 20<br>主线阶段门槛　6|
|[烧毁的城志](../game/quests/quest_defs.gd)<br>burnt_annals|支线 11|目标　在图书馆里找到被烧过的城志<br>地点　王立图书馆<br>发布 → 交付　洛温 / rowan → 洛温 / rowan<br>条件　物品 烧焦的城志 / annals ×1<br>奖励　永久全抗 5<br>主线阶段门槛　8|
|[最后的卫兵](../game/quests/quest_defs.gd)<br>last_guard|支线 12|目标　让内城的「最后的卫兵」安息<br>地点　内城<br>发布 → 交付　卡姆 / cam → 卡姆 / cam<br>条件　标记 last_guard ×1<br>奖励　暗金 卫城长枪<br>主线阶段门槛　8|
|[未寄出的信](../game/quests/quest_defs.gd)<br>letters|收集链 13|目标　把水底的信交给收信人<br>地点　淤泥河滩、外城废街、运河区、内城<br>交付方式　逐封交给对应收信人<br>条件　标记 letters_done ×1<br>奖励　暗金 邮差的铜铃<br>写给一位姑娘　淤泥河滩（支路尽头） → 贝壳婆婆 / shell<br>写给儿子　外城废街（支路尽头） → 萨尔 / sal<br>写给妹妹　运河区（支路尽头） → 奥莎 / osha<br>写给丈夫　内城（支路尽头） → 贝恩 / bain|
|[替班的人](../game/quests/quest_defs.gd)<br>stand_in|支线 14|目标　找到老布伦弟弟的矿灯<br>地点　名牌窖<br>发布 → 交付　老布伦 / brun → 老布伦 / brun<br>条件　物品 老矿灯 / brother_lamp ×1<br>奖励　折扣百分比 10、经验单位 150、金币单位 125、商人 老布伦<br>主线阶段门槛　14|
|[黑曜石的歌](../game/quests/quest_defs.gd)<br>obsidian_song|支线 15|目标　找到洞底那块会响的黑曜石，听一听<br>地点　黑曜洞窟<br>发布 → 交付　洛温 / rowan → 洛温 / rowan<br>条件　标记 obsidian_song ×1<br>奖励　永久全抗 5<br>主线阶段门槛　12|
|[不肯走的狗](../game/quests/quest_defs.gd)<br>stubborn_dog|支线 16|目标　找到守在熔渣海的老狗，把它带回来<br>地点　熔渣海<br>发布 → 交付　科尔 / cole → 科尔 / cole<br>条件　标记 dog ×1<br>奖励　永久生命基值 20<br>主线阶段门槛　11|
|[老风箱](../game/quests/quest_defs.gd)<br>bellows|收集链 17|目标　把风箱零件交给薇拉<br>地点　灰雪坡、旧矿道、熔渣海、铸造厂外场<br>交付方式　薇拉 / vera<br>条件　标记 bellows_done ×1<br>奖励　暗金 吉姆的矿灯<br>风箱的铜皮　灰雪坡（支路尽头）<br>铁管接头　旧矿道（支路尽头）<br>绞盘齿轮　熔渣海（支路尽头）<br>风箱主轴　铸造厂外场（支路尽头）|
|[最后一道闸](../game/quests/quest_defs.gd)<br>last_sluice|支线 18|目标　把门前的轮盘转到底<br>地点　门前<br>发布 → 交付　贝恩 / bain → 贝恩 / bain<br>条件　标记 gate_wheel ×1<br>奖励　永久生命基值 20<br>主线阶段门槛　16|
|[守门人的名册](../game/quests/quest_defs.gd)<br>watcher_roll|支线 19|目标　找回守门人的名册<br>地点　守门人的墓<br>发布 → 交付　瑟恩 / sern → 瑟恩 / sern<br>条件　物品 守门人的名册 / roster ×1<br>奖励　经验单位 375、金币单位 200、永久全抗 5<br>主线阶段门槛　16|
|[最后的钟](../game/quests/quest_defs.gd)<br>last_bell|收集链 20|目标　把铜交给薇拉<br>地点　断崖栈道、古战场、低语回廊<br>交付方式　薇拉 / vera<br>条件　标记 bell_cast ×1<br>奖励　暗金 守门人的钟舌<br>守门人的铜号　断崖栈道（支路尽头）<br>诸国的军旗杆头　古战场（支路尽头）<br>封印上的铜钉　低语回廊（支路尽头）|
|[系布条的人](../game/quests/quest_defs.gd)<br>cloth_strip|支线 21|目标　找到娜妲丈夫的木桩，把她系的布条带回来<br>地点　献祭长堤<br>发布 → 交付　娜妲 / nada → 娜妲 / nada<br>条件　物品 红布条 / cloth_strip ×1<br>奖励　金币单位 800<br>主线阶段门槛　24|
|[瓶子里的信](../game/quests/quest_defs.gd)<br>bottles|支线 22|目标　找到三个搁浅的瓶子（退潮时才捡得到）<br>地点　渔市、下城水巷、沉船墓地<br>发布 → 交付　凯洛 / kailo → 凯洛 / kailo<br>条件　物品 瓶子里的信 / bottle ×3<br>奖励　金币单位 900<br>主线阶段门槛　20|
|[守塔人的日志](../game/quests/quest_defs.gd)<br>keeper_log|支线 23|目标　去灯塔找守塔人的日志，交给哈康<br>地点　灯塔 塔身<br>发布 → 交付　老鲁 / lu → 哈康 / hakon<br>条件　物品 守塔人的日志 / keeper_log ×1<br>奖励　金币单位 1000<br>主线阶段门槛　21|
|[一条船](../game/quests/quest_defs.gd)<br>boat|收集链 24|目标　把船的零件交给老鲁<br>地点　沉船墓地、渔市、献祭长堤、灯塔 灯室<br>交付方式　老鲁 / lu<br>条件　标记 boat_done ×1<br>奖励　暗金 老鲁的罗盘<br>一段完好的龙骨　沉船墓地（船舱里）<br>一卷没烂的帆　渔市（岔路尽头）<br>绑人的缆绳　献祭长堤（岔出去的平台）<br>守塔人的罗盘　灯塔（顶层的灯室）|
|[冰里的人](../game/quests/quest_defs.gd)<br>ice_people|支线 25|目标　在冰瀑栈道点着冰里的人身边的火，守住，把人救出来<br>地点　冰瀑栈道<br>发布 → 交付　达莎 / dasha → 达莎 / dasha<br>条件　计数 救出冰中人 / ice_saved ×5<br>奖励　金币单位 1000<br>主线阶段门槛　31|
|[向导的铃](../game/quests/quest_defs.gd)<br>guide_bell|支线 26|目标　在冻湖下山的路边找到瓦西里的铜铃，带给奥莉加<br>地点　冻湖<br>发布 → 交付　奥莉加 / olga → 奥莉加 / olga<br>条件　物品 向导的铜铃 / guide_bell ×1<br>奖励　金币单位 1000<br>主线阶段门槛　29|
|[猎人的套索](../game/quests/quest_defs.gd)<br>snare|支线 27|目标　在冰洞温泉边找到马特维的套索，带给他<br>地点　冰洞温泉<br>发布 → 交付　马特维 / matvey → 马特维 / matvey<br>条件　物品 马特维的套索 / snare ×1<br>奖励　金币单位 1000<br>主线阶段门槛　31|
|[路标](../game/quests/quest_defs.gd)<br>signposts|收集链 28|目标　把路标交给叶菲姆<br>地点　炭窑坡、冻湖、风口、冰洞温泉<br>交付方式　叶菲姆 / yefim<br>条件　标记 signposts_done ×1<br>奖励　暗金 翻山人的靴子<br>第一根路标　炭窑坡（岔路尽头）<br>第二根路标　冻湖（商队的货车底下）<br>第三根路标　风口（一根大冰柱后面）<br>瓦西里刻的最后一根路标　冰洞温泉（最里面）|

## 职业遗物

|名称 / ID|分类|规则与参数|
|---|---|---|
|[霜鬃部族的圣物](../game/quests/quest_defs.gd)<br>berserker|狂战士|目标　找回被掠走的部族圣物<br>霜鬃战角　修道院外庭 · 「鞭刑官」 · 生命 15 · 增强伤害 5<br>霜鬃战旗　运河区 · 「渔王」 · 生命 20 · 增强伤害 5<br>霜鬃战鼓　熔渣海 · 「黑烟」 · 生命 25 · 增强伤害 5<br>霜鬃战冠　古战场 · 「不肯倒下的旗手」 · 生命 30 · 增强伤害 5<br>最终奖励　霜鬃传承之冠 / u_frostmane_crown|
|[导师的刻印石板](../game/quests/quest_defs.gd)<br>mage|元素法师|目标　找回导师沿路留下的刻印石板<br>第一块石板　修道院外庭 · 「鞭刑官」 · 怒气上限 8 · 法术增强 5<br>第二块石板　运河区 · 「渔王」 · 怒气上限 10 · 法术增强 5<br>第三块石板　熔渣海 · 「黑烟」 · 怒气上限 12 · 法术增强 5<br>第四块石板　古战场 · 「不肯倒下的旗手」 · 怒气上限 15 · 法术增强 5<br>最终奖励　导师的星盘 / u_mentor_astrolabe|
|[守夜人的骨铃](../game/quests/quest_defs.gd)<br>necro|死灵法师|目标　找回守夜人的四枚骨铃<br>门铃　修道院外庭 · 「鞭刑官」 · 召唤物生命 5 · 怒气上限 8<br>送铃　运河区 · 「渔王」 · 召唤物生命 5 · 怒气上限 10<br>归铃　熔渣海 · 「黑烟」 · 召唤物生命 5 · 怒气上限 12<br>传铃　古战场 · 「不肯倒下的旗手」 · 召唤物生命 5 · 怒气上限 15<br>最终奖励　守夜人的长明骨颅 / u_vigil_skull|

## 任务物品

|名称 / ID|分类|规则与参数|
|---|---|---|
|[烧焦的城志](../game/quests/quest_defs.gd)<br>annals|任务道具|提示　书架上搁着半部城志，那一个月被烧掉了<br>关联　烧毁的城志|
|[报潮人的钟锤](../game/quests/quest_defs.gd)<br>bell_clapper|任务道具|提示　钟锤的木柄上刻着一个名字：小海<br>关联　钟晚了|
|[铜](../game/quests/quest_defs.gd)<br>bell_copper|任务道具|关联　特殊事件或收集|
|[风箱零件](../game/quests/quest_defs.gd)<br>bellows_part|任务道具|关联　特殊事件或收集|
|[船的零件](../game/quests/quest_defs.gd)<br>boat_part|任务道具|关联　特殊事件或收集|
|[瓶子里的信](../game/quests/quest_defs.gd)<br>bottle|任务道具|关联　瓶子里的信|
|[老矿灯](../game/quests/quest_defs.gd)<br>brother_lamp|任务道具|提示　焦骨怀里抱着一盏矿灯，灯上刻着一个“布”字<br>关联　替班的人|
|[一根柴](../game/quests/quest_defs.gd)<br>cabin_firewood|任务道具|提示　柴劈得整整齐齐，上面落着二十年的灰<br>关联　猎人小屋|
|[吊索的铁钩](../game/quests/quest_defs.gd)<br>cable_hook|任务道具|提示　灼喉肚子里滚出一只烧黑的大铁钩<br>关联　断了的吊索|
|[商队的账本](../game/quests/quest_defs.gd)<br>caravan_ledger|任务道具|提示　钱箱底下压着账本：最后一页的字被冻得发脆<br>关联　商队的账|
|[红布条](../game/quests/quest_defs.gd)<br>cloth_strip|任务道具|提示　木桩上系着一根红布条，十年了，还是红的<br>关联　系布条的人|
|[铜名牌](../game/quests/quest_defs.gd)<br>copper_tag|任务道具|提示　没有矿工。只有一面墙的铜名牌，从地面一直挂到看不见的地方<br>关联　一面墙的名牌|
|[开启风门](../game/quests/quest_defs.gd)<br>damper|进度计数（说明名）|关联　抽签日|
|[塞拉菲娜的日记](../game/quests/quest_defs.gd)<br>diary|任务道具|关联　塞拉菲娜的日记|
|[萨尔家的旧箱子](../game/quests/quest_defs.gd)<br>family_box|任务道具|提示　货箱撬开了：里面不是货<br>关联　最后一箱货|
|[渡口的铜铃](../game/quests/quest_defs.gd)<br>ferry_bell|任务道具|提示　溺钩的铁链上，挂着断桥渡的铜铃<br>关联　夜里的敲船声|
|[炉门的钥匙](../game/quests/quest_defs.gd)<br>furnace_key|任务道具|提示　铁砧腰上掉下一把烧黑的大钥匙<br>关联　铸造厂的监工|
|[向导的铜铃](../game/quests/quest_defs.gd)<br>guide_bell|任务道具|关联　向导的铃|
|[救出冰中人](../game/quests/quest_defs.gd)<br>ice_saved|进度计数（说明名）|关联　冰里的人|
|[守塔人的日志](../game/quests/quest_defs.gd)<br>keeper_log|任务道具|关联　守塔人的日志|
|[奥德的钥匙串](../game/quests/quest_defs.gd)<br>keys|任务道具|提示　掘墓人身上掉下一串旧钥匙<br>关联　不安的亡者|
|[老萨韦利的窑火](../game/quests/quest_defs.gd)<br>kiln_fire|任务道具|提示　头目的灯笼还热着：里面是老萨韦利的窑火<br>关联　火种|
|[盗墓贼的账本](../game/quests/quest_defs.gd)<br>ledger|任务道具|提示　盗墓贼怀里揣着一本沾血的账本<br>关联　盗墓贼的账本|
|[未寄出的信](../game/quests/quest_defs.gd)<br>letter|任务道具|关联　特殊事件或收集|
|[献祭名单](../game/quests/quest_defs.gd)<br>lot_list|任务道具|提示　公告板上最新的那张名单：最后一行是“米拉”<br>关联　名册|
|[艾琳的笔记](../game/quests/quest_defs.gd)<br>notes|任务道具|提示　找到了艾琳的笔记<br>关联　炼金师的笔记|
|[沃伦队长的佩剑](../game/quests/quest_defs.gd)<br>oath_sword|任务道具|提示　遗骨旁立着一把剑，剑柄上刻着一只鹰<br>关联　老兵的誓言|
|[职业遗物进度](../game/quests/quest_defs.gd)<br>relic|进度计数（说明名）|关联　职业长线|
|[丹的婚戒](../game/quests/quest_defs.gd)<br>ring|任务道具|提示　丹的尸体旁边，泥里埋着一枚婚戒<br>关联　荒野里的哭声|
|[守门人的名册](../game/quests/quest_defs.gd)<br>roster|任务道具|提示　石台上摊着一本厚册子，一千年的名字<br>关联　守门人的名册|
|[王印](../game/quests/quest_defs.gd)<br>royal_seal|任务道具|关联　特殊事件或收集|
|[开闸手令](../game/quests/quest_defs.gd)<br>royal_writ|任务道具|提示　铁箱里压着一道手令：“三闸齐开。”下面盖着国王的印<br>关联　盖着王印的手令|
|[补网的梭子](../game/quests/quest_defs.gd)<br>shuttle|任务道具|提示　暗格是空的，只有一根补网的梭子，磨得发亮<br>关联　更老的城|
|[圣徽碎片](../game/quests/quest_defs.gd)<br>sigil|任务道具|关联　破碎的圣徽|
|[路标](../game/quests/quest_defs.gd)<br>signpost|任务道具|关联　特殊事件或收集|
|[开启水闸](../game/quests/quest_defs.gd)<br>sluice|进度计数（说明名）|关联　放水|
|[闸钥匙](../game/quests/quest_defs.gd)<br>sluice_key|任务道具|提示　铁颚倒下了，闸钥匙掉在地上<br>关联　老闸工|
|[马特维的套索](../game/quests/quest_defs.gd)<br>snare|任务道具|关联　猎人的套索|
|[阅读碑文](../game/quests/quest_defs.gd)<br>stele|进度计数（说明名）|关联　三块碑文|
|[城主的名册](../game/quests/quest_defs.gd)<br>tide_roll|任务道具|提示　账房桌上摊着名册，翻到了最后一页<br>关联　名册|
|[守门人的徽章](../game/quests/quest_defs.gd)<br>watcher_badge|任务道具|提示　千面塌下去，地上滚落一把铜徽章<br>关联　不见了的守门人|

## 角色与对话

|名称 / ID|分类|规则与参数|
|---|---|---|
|[小锚](../game/quests/quest_defs.gd)<br>anchor|孩子|身份　孩子|
|[贝恩](../game/quests/quest_defs.gd)<br>bain|老闸工|发布　最后一道闸、老闸工、放水<br>交付　最后一道闸、老闸工、盖着王印的手令<br>身份　老闸工|
|[贝拉](../game/quests/quest_defs.gd)<br>bella|村民|交付　荒野里的哭声<br>身份　村民|
|[小鳔](../game/quests/quest_defs.gd)<br>biao|渔家孩子|出现条件　{"flag":"biao"}<br>身份　渔家孩子|
|[布兰](../game/quests/quest_defs.gd)<br>bran|守卫|发布　清剿蝙蝠窝<br>交付　清剿蝙蝠窝<br>身份　守卫|
|[卡姆](../game/quests/quest_defs.gd)<br>cam|老兵|发布　最后的卫兵<br>交付　最后的卫兵<br>身份　老兵|
|[科尔](../game/quests/quest_defs.gd)<br>cole|守桥人|发布　不肯走的狗<br>交付　不肯走的狗<br>身份　守桥人|
|[老狗](../game/quests/quest_defs.gd)<br>dog|矿工的狗|出现条件　{"flag":"dog"}<br>身份　矿工的狗|
|[艾拉](../game/quests/quest_defs.gd)<br>ela|矿工遗孀|身份　矿工遗孀|
|[守火塘的男人](../game/quests/quest_defs.gd)<br>grisha|守火塘|发布　天亮<br>交付　窗口<br>身份　守火塘|
|[哈康](../game/quests/quest_defs.gd)<br>hakon|港务长|发布　钟晚了、更老的城、名册<br>交付　守塔人的日志、上岸、钟晚了、盐婆、被带走的人、名册<br>身份　港务长|
|[赫尔达](../game/quests/quest_defs.gd)<br>helda|老炉长|发布　断了的吊索、熔炉之主、抽签日、一面墙的名牌<br>交付　铸造厂的监工、断了的吊索、一面墙的名牌<br>身份　老炉长|
|[老霍布](../game/quests/quest_defs.gd)<br>hob|农夫|发布　盗墓贼的账本<br>交付　盗墓贼的账本<br>身份　农夫|
|[吉姆](../game/quests/quest_defs.gd)<br>jim|老矿工|身份　老矿工|
|[琳](../game/quests/quest_defs.gd)<br>lin|船娘|发布　冰窖里的孩子<br>交付　冰窖里的孩子<br>身份　船娘|
|[老鲁](../game/quests/quest_defs.gd)<br>lu|船夫|发布　守塔人的日志<br>身份　船夫|
|[马特维](../game/quests/quest_defs.gd)<br>matvey|老猎人|发布　猎人小屋、猎人的套索、狼道<br>交付　猎人的套索、狼道<br>身份　老猎人|
|[补网的女人](../game/quests/quest_defs.gd)<br>mira|补网|发布　退潮<br>交付　更老的城<br>身份　补网|
|[娜妲](../game/quests/quest_defs.gd)<br>nada|寡妇|发布　系布条的人、被带走的人<br>交付　系布条的人<br>身份　寡妇|
|[奥莉加](../game/quests/quest_defs.gd)<br>olga|向导的妻子|发布　向导的铃<br>交付　向导的铃<br>身份　向导的妻子|
|[奥莎](../game/quests/quest_defs.gd)<br>osha|断桥渡的长老|发布　夜里的敲船声、骸骨君王、盖着王印的手令<br>交付　夜里的敲船声、放水<br>身份　断桥渡的长老|
|[小帕沙](../game/quests/quest_defs.gd)<br>pasha|孩子|身份　孩子|
|[小皮普](../game/quests/quest_defs.gd)<br>pip|村里的孩子|身份　村里的孩子|
|[老雷格](../game/quests/quest_defs.gd)<br>reg|佣兵队长|身份　佣兵队长|
|[罗莎](../game/quests/quest_defs.gd)<br>rosa|报潮人的妻子|身份　报潮人的妻子|
|[洛温](../game/quests/quest_defs.gd)<br>rowan|吟游诗人|发布　沉默的钟、烧毁的城志、黑曜石的歌<br>交付　沉默的钟、烧毁的城志、黑曜石的歌<br>身份　吟游诗人|
|[瑟恩](../game/quests/quest_defs.gd)<br>sern|最后的守门人|发布　不见了的守门人、三块碑文、走进去、守门人的名册<br>交付　第四重封印、不见了的守门人、守门人的名册<br>身份　最后的守门人|
|[提姆](../game/quests/quest_defs.gd)<br>tim|玛拉的学徒|出现条件　{"flag":"apprentice"}<br>身份　玛拉的学徒|
|[托马](../game/quests/quest_defs.gd)<br>tomas|守卫|身份　守卫|
|[托斯](../game/quests/quest_defs.gd)<br>tos|守夜人|身份　守夜人|
|[塔克](../game/quests/quest_defs.gd)<br>tuck|矿工家的少年|交付　抽签日<br>身份　矿工家的少年|
|[薇拉](../game/quests/quest_defs.gd)<br>vera|铸工|身份　铸工|
|[温德](../game/quests/quest_defs.gd)<br>wend|深渊记录员|身份　深渊记录员|
|[叶菲姆](../game/quests/quest_defs.gd)<br>yefim|驿站管事|发布　火种、窗口<br>交付　猎人小屋、商队的账、上山<br>身份　驿站管事|
|[艾琳](../game/quests/quest_defs.gd)<br>eileen|炼金师|发布　炼金师的笔记<br>交付　炼金师的笔记<br>身份　炼金师|
|[独眼库伯](../game/quests/quest_defs.gd)<br>kuber|赌徒|身份　赌徒|
|[玛拉](../game/quests/quest_defs.gd)<br>mara|灰石村的商人|发布　走失的学徒<br>交付　走失的学徒<br>身份　灰石村的商人|
|[诺拉](../game/quests/quest_defs.gd)<br>nora|药师|身份　药师|
|[贝壳婆婆](../game/quests/quest_defs.gd)<br>shell|赌徒|身份　赌徒|
|[萨尔](../game/quests/quest_defs.gd)<br>sal|打捞商|发布　最后一箱货<br>交付　最后一箱货<br>身份　打捞商|
|[老萨韦利](../game/quests/quest_defs.gd)<br>savely|烧炭的|交付　火种<br>身份　烧炭的|
|[达莎](../game/quests/quest_defs.gd)<br>dasha|凿冰的|发布　冰里的人<br>交付　冰里的人<br>身份　凿冰的|
|[费多尔](../game/quests/quest_defs.gd)<br>fyodor|货郎|发布　商队的账<br>身份　货郎|
|[老萨格](../game/quests/quest_defs.gd)<br>sag|熬盐的|发布　盐婆<br>身份　熬盐的|
|[凯洛](../game/quests/quest_defs.gd)<br>kailo|捞瓶子的|发布　瓶子里的信<br>交付　瓶子里的信<br>身份　捞瓶子的|
|[科班](../game/quests/quest_defs.gd)<br>koban|捞货的|身份　捞货的|
|[敲石人](../game/quests/quest_defs.gd)<br>knocker|赌徒|身份　赌徒|
|[老布伦](../game/quests/quest_defs.gd)<br>brun|矿工头|发布　铸造厂的监工、替班的人<br>交付　替班的人<br>身份　矿工头|
|[冰魔的化身](../game/quests/quest_defs.gd)<br>frost|肖像|身份　查看对话肖像定义|
|[古代狂战士的化身](../game/quests/quest_defs.gd)<br>war|肖像|身份　查看对话肖像定义|
|[堕落国王的化身](../game/quests/quest_defs.gd)<br>king|肖像|身份　查看对话肖像定义|
|[塞拉菲娜](../game/quests/quest_defs.gd)<br>serafina|肖像|身份　查看对话肖像定义|
|[智者](../game/quests/quest_defs.gd)<br>sage|肖像|身份　查看对话肖像定义|
|[格雷戈](../game/quests/quest_defs.gd)<br>gregor|肖像|发布　不安的亡者、老兵的誓言<br>交付　不安的亡者、老兵的誓言<br>身份　查看对话肖像定义|
|[水魔王的化身](../game/quests/quest_defs.gd)<br>tide|肖像|身份　查看对话肖像定义|
|[火焰恶魔的化身](../game/quests/quest_defs.gd)<br>ember|肖像|身份　查看对话肖像定义|
|[瘟疫法师的化身](../game/quests/quest_defs.gd)<br>plague|肖像|身份　查看对话肖像定义|
|[莉娅](../game/quests/quest_defs.gd)<br>lia|肖像|发布　第四重封印、第一个逃走的修女、破碎的圣徽、荒野里的哭声<br>交付　塞拉菲娜的日记、第一个逃走的修女、三块碑文<br>身份　查看对话肖像定义|
|[邪恶术士的化身](../game/quests/quest_defs.gd)<br>warlock|肖像|身份　查看对话肖像定义|

## 幕与路线

|名称 / ID|分类|规则与参数|
|---|---|---|
|[第一幕](../game/world/region_defs.gd)<br>town|灰石村|路线　灰石村 → 血色荒野 → 獠牙巢穴 → 枯骨丘陵 → 墓地 → 掘墓人墓园 → 灰雾沼泽 → 地下墓穴 第 1 层 → 地下墓穴 第 2 层 → 地下墓穴 第 3 层 → 修道院外庭 → 修道院 第 1 层 → 修道院 第 2 层 → 圣堂<br>类型　剧情|
|[第二幕](../game/world/region_defs.gd)<br>duanqiao|断桥渡|路线　断桥渡 → 淤泥河滩 → 溺钩泥沟 → 外城废街 → 旧闸房 → 运河区 → 王城水道 → 内城 → 王宫 → 骨之圣所<br>前置任务　血之女王<br>类型　剧情|
|[第三幕](../game/world/region_defs.gd)<br>xuantie|悬铁镇|路线　悬铁镇 → 灰雪坡 → 灼喉裂谷 → 旧矿道 → 熔渣海 → 铸造厂外场 → 铸造大厅 → 炉心 → 火之圣所<br>前置任务　骸骨君王<br>类型　剧情|
|[第四幕](../game/world/region_defs.gd)<br>wangmen|望门堡|路线　望门堡 → 断崖栈道 → 古战场 → 低语回廊 → 门前 → 门里<br>前置任务　熔炉之主<br>类型　剧情|
|[第五幕](../game/world/region_defs.gd)<br>roofs|屋脊巷|路线　屋脊巷 → 礁石滩 → 栈桥码头 → 渔市 → 盐场 → 下城水巷 → 潮钟楼 → 沉船墓地 → 献祭长堤 → 海床老城 → 城主府 一楼 → 城主府 二楼 → 城主府 三楼 → 潮汐祭台<br>前置任务　走进去<br>类型　外传，另需等级或难度条件|
|[第六幕](../game/world/region_defs.gd)<br>hearth|炉边驿|路线　炉边驿 → 雪线 → 炭窑坡 → 冻河磨坊 → 冻湖 → 狼道 → 风口 → 冰瀑栈道 → 半山雪坳 → 避风屋<br>前置任务　走进去<br>类型　外传，另需等级或难度条件|
|[第七幕](../game/world/region_defs.gd)<br>night_tavern|长夜酒馆|路线　长夜酒馆 → 焦土 → 浅水滩 → 古战场 → 献祭坛 → 冰湖 → 瘟疫之地 → 白骨王宫<br>前置任务　走进去<br>类型　外传，另需等级或难度条件|

## 区域

|名称 / ID|分类|规则与参数|
|---|---|---|
|[灰石村](../game/world/region_defs.gd)<br>town|第一幕 / 城镇|下一站　血色荒野<br>地图资源　town/greystone|
|[血色荒野](../game/world/region_defs.gd)<br>wilds|第一幕 / 野外|定义等级　1～5<br>下一站　獠牙巢穴<br>支路　小鬼地洞<br>具名敌人　「疤脸」格鲁克<br>地图资源　wilds|
|[獠牙巢穴](../game/world/region_defs.gd)<br>tusk_den|第一幕 / 野外|定义等级　7～8<br>下一站　枯骨丘陵<br>首领　獠牙 / tusk<br>相关任务　荒野里的哭声<br>地图资源　wilds|
|[枯骨丘陵](../game/world/region_defs.gd)<br>bone_hills|第一幕 / 野外|定义等级　8～11<br>下一站　墓地<br>支路　盗墓贼地道<br>具名敌人　「老白牙」<br>地图资源　bone_hills|
|[墓地](../game/world/region_defs.gd)<br>graveyard|第一幕 / 野外|定义等级　11～12<br>下一站　掘墓人墓园<br>支路　古老陵墓 第 1 层<br>具名敌人　「守墓人」马洛<br>地图资源　graveyard|
|[掘墓人墓园](../game/world/region_defs.gd)<br>gravedigger_yard|第一幕 / 野外|定义等级　13～14<br>下一站　灰雾沼泽<br>首领　掘墓人 / gravedigger<br>相关任务　不安的亡者<br>地图资源　graveyard|
|[灰雾沼泽](../game/world/region_defs.gd)<br>fog_marsh|第一幕 / 野外|定义等级　13～15<br>下一站　地下墓穴 第 1 层<br>支路　沉没礼拜堂<br>具名敌人　「烂泥婆婆」<br>地图资源　fog_marsh|
|[地下墓穴 第 1 层](../game/world/region_defs.gd)<br>catacombs_1|第一幕 / 地牢|定义等级　15～16<br>下一站　地下墓穴 第 2 层<br>地图资源　catacombs|
|[地下墓穴 第 2 层](../game/world/region_defs.gd)<br>catacombs_2|第一幕 / 地牢|定义等级　15～16<br>下一站　地下墓穴 第 3 层<br>支路　蝙蝠深坑 第 1 层<br>具名敌人　「掘洞者」<br>地图资源　catacombs|
|[地下墓穴 第 3 层](../game/world/region_defs.gd)<br>catacombs_3|第一幕 / 地牢|定义等级　16～17<br>下一站　修道院外庭<br>首领　溃腐之母 / rot_mother<br>相关任务　炼金师的笔记<br>地图资源　catacombs|
|[修道院外庭](../game/world/region_defs.gd)<br>cloister|第一幕 / 野外|定义等级　17～18<br>下一站　修道院 第 1 层<br>支路　废弃钟楼 第 1 层<br>相关任务　职业长线<br>具名敌人　「鞭刑官」<br>地图资源　cloister|
|[修道院 第 1 层](../game/world/region_defs.gd)<br>monastery|第一幕 / 地牢|定义等级　18～19<br>下一站　修道院 第 2 层<br>相关任务　破碎的圣徽<br>具名敌人　「黑骑士」奥朗<br>地图资源　monastery|
|[修道院 第 2 层](../game/world/region_defs.gd)<br>monastery_2|第一幕 / 地牢|定义等级　19～20<br>下一站　圣堂<br>相关任务　塞拉菲娜的日记、破碎的圣徽<br>地图资源　monastery|
|[圣堂](../game/world/region_defs.gd)<br>sanctum|第一幕 / 固定|定义等级　19～19<br>首领　血之女王 / blood_queen<br>相关任务　血之女王<br>地图资源　fixed/sanctum|
|[断桥渡](../game/world/region_defs.gd)<br>duanqiao|第二幕 / 城镇|下一站　淤泥河滩<br>地图资源　town/duanqiao|
|[淤泥河滩](../game/world/region_defs.gd)<br>mud_flats|第二幕 / 野外|定义等级　19～20<br>下一站　溺钩泥沟<br>支路　沉船墓场<br>相关任务　未寄出的信<br>具名敌人　「老水鬼」<br>地图资源　mud_flats|
|[溺钩泥沟](../game/world/region_defs.gd)<br>hook_ditch|第二幕 / 野外|定义等级　20～21<br>下一站　外城废街<br>首领　溺钩 / drown_hook<br>相关任务　夜里的敲船声<br>地图资源　mud_flats|
|[外城废街](../game/world/region_defs.gd)<br>outer_city|第二幕 / 野外|定义等级　20～21<br>下一站　旧闸房<br>相关任务　未寄出的信<br>具名敌人　「巡夜官」<br>地图资源　sunken_city|
|[旧闸房](../game/world/region_defs.gd)<br>old_sluice|第二幕 / 地牢|定义等级　21～22<br>下一站　运河区<br>首领　铁颚 / iron_jaw<br>相关任务　老闸工、放水<br>地图资源　waterway|
|[运河区](../game/world/region_defs.gd)<br>canal_ward|第二幕 / 野外|定义等级　21～22<br>下一站　王城水道<br>支路　渔王冰窖<br>相关任务　未寄出的信、放水、职业长线<br>具名敌人　「渔王」<br>地图资源　canal|
|[王城水道](../game/world/region_defs.gd)<br>royal_drains|第二幕 / 地牢|定义等级　22～23<br>下一站　内城<br>相关任务　放水<br>具名敌人　「守闸的老兵」<br>地图资源　waterway|
|[内城](../game/world/region_defs.gd)<br>inner_city|第二幕 / 野外|定义等级　23～24<br>下一站　王宫<br>支路　王立图书馆<br>相关任务　最后的卫兵、未寄出的信、盖着王印的手令<br>具名敌人　「最后的卫兵」<br>地图资源　sunken_city|
|[王宫](../game/world/region_defs.gd)<br>palace|第二幕 / 地牢|定义等级　23～24<br>下一站　骨之圣所<br>相关任务　骸骨君王<br>具名敌人　「首席书记官」<br>地图资源　palace|
|[骨之圣所](../game/world/region_defs.gd)<br>bone_sanctum|第二幕 / 固定|定义等级　24～24<br>首领　骸骨君王 / bone_king<br>相关任务　骸骨君王<br>地图资源　fixed/bone_sanctum|
|[悬铁镇](../game/world/region_defs.gd)<br>xuantie|第三幕 / 城镇|下一站　灰雪坡<br>地图资源　town/xuantie|
|[灰雪坡](../game/world/region_defs.gd)<br>ash_slope|第三幕 / 野外|定义等级　24～25<br>下一站　灼喉裂谷<br>相关任务　老风箱<br>具名敌人　「灰雪里的工头」<br>地图资源　scorched|
|[灼喉裂谷](../game/world/region_defs.gd)<br>burn_rift|第三幕 / 野外|定义等级　24～25<br>下一站　旧矿道<br>首领　灼喉 / burn_throat<br>相关任务　断了的吊索<br>地图资源　scorched|
|[旧矿道](../game/world/region_defs.gd)<br>old_mine|第三幕 / 地牢|定义等级　25～26<br>下一站　熔渣海<br>支路　名牌窖<br>相关任务　老风箱、一面墙的名牌<br>具名敌人　「最后一班的矿工」<br>地图资源　mine|
|[熔渣海](../game/world/region_defs.gd)<br>slag_sea|第三幕 / 野外|定义等级　25～26<br>下一站　铸造厂外场<br>支路　黑曜洞窟<br>相关任务　老风箱、职业长线、不肯走的狗<br>具名敌人　「黑烟」<br>地图资源　scorched|
|[铸造厂外场](../game/world/region_defs.gd)<br>foundry_yard|第三幕 / 野外|定义等级　26～27<br>下一站　铸造大厅<br>首领　铁砧 / anvil_boss<br>相关任务　铸造厂的监工、老风箱<br>地图资源　foundry|
|[铸造大厅](../game/world/region_defs.gd)<br>foundry_hall|第三幕 / 地牢|定义等级　27～28<br>下一站　炉心<br>相关任务　抽签日<br>具名敌人　「老熔炉」<br>地图资源　foundry|
|[炉心](../game/world/region_defs.gd)<br>furnace_heart|第三幕 / 地牢|定义等级　27～28<br>下一站　火之圣所<br>相关任务　熔炉之主<br>具名敌人　「守炉门的人」<br>地图资源　foundry|
|[火之圣所](../game/world/region_defs.gd)<br>fire_sanctum|第三幕 / 固定|定义等级　28～28<br>首领　熔炉之主 / furnace_lord<br>相关任务　熔炉之主<br>地图资源　fixed/fire_sanctum|
|[望门堡](../game/world/region_defs.gd)<br>wangmen|第四幕 / 城镇|下一站　断崖栈道<br>相关任务　第四重封印<br>地图资源　town/wangmen|
|[断崖栈道](../game/world/region_defs.gd)<br>cliff_road|第四幕 / 野外|定义等级　28～29<br>下一站　古战场<br>相关任务　最后的钟<br>具名敌人　「巡崖的人」<br>地图资源　abyss_cliff|
|[古战场](../game/world/region_defs.gd)<br>old_field|第四幕 / 野外|定义等级　28～29<br>下一站　低语回廊<br>支路　守门人的墓<br>首领　千面 / thousand_face<br>相关任务　最后的钟、不见了的守门人、职业长线<br>具名敌人　「不肯倒下的旗手」<br>地图资源　abyss_cliff|
|[低语回廊](../game/world/region_defs.gd)<br>whisper_hall|第四幕 / 地牢|定义等级　29～30<br>下一站　门前<br>相关任务　最后的钟、三块碑文<br>具名敌人　「说话的人」<br>地图资源　void_hall|
|[门前](../game/world/region_defs.gd)<br>gate_front|第四幕 / 地牢|定义等级　30～31<br>下一站　门里<br>相关任务　最后一道闸、走进去<br>地图资源　void_hall|
|[门里](../game/world/region_defs.gd)<br>gate_inside|第四幕 / 固定|定义等级　30～30<br>首领　暗黑之神 / dark_god<br>相关任务　走进去<br>地图资源　fixed/gate_inside|
|[屋脊巷](../game/world/region_defs.gd)<br>roofs|第五幕 / 城镇|下一站　礁石滩<br>地图资源　town/roofs|
|[礁石滩](../game/world/region_defs.gd)<br>reef_beach|第五幕 / 野外|定义等级　31～32<br>下一站　栈桥码头<br>相关任务　上岸<br>具名敌人　「搁浅的老蟹王」<br>地图资源　reef|
|[栈桥码头](../game/world/region_defs.gd)<br>pier_docks|第五幕 / 野外|定义等级　32～33<br>下一站　渔市<br>支路　灯塔 塔脚礁石<br>相关任务　名册<br>具名敌人　「金签」<br>地图资源　harbor|
|[渔市](../game/world/region_defs.gd)<br>fish_market|第五幕 / 野外|定义等级　33～34<br>下一站　盐场<br>相关任务　一条船、瓶子里的信、名册<br>具名敌人　「鱼市的老板」<br>地图资源　fishmarket|
|[盐场](../game/world/region_defs.gd)<br>salt_works|第五幕 / 野外|定义等级　34～35<br>下一站　下城水巷<br>首领　盐婆 / salt_hag<br>相关任务　盐婆<br>具名敌人　「第一个被腌的人」<br>地图资源　saltpans|
|[下城水巷](../game/world/region_defs.gd)<br>lower_canals|第五幕 / 野外|定义等级　35～36<br>下一站　潮钟楼<br>相关任务　瓶子里的信、钟晚了<br>具名敌人　「水闸看守」<br>地图资源　lowcanal|
|[潮钟楼](../game/world/region_defs.gd)<br>tide_bell|第五幕 / 野外|定义等级　36～36<br>下一站　沉船墓地<br>首领　报潮人埃里克 / tide_caller<br>相关任务　钟晚了<br>地图资源　belltower|
|[沉船墓地](../game/world/region_defs.gd)<br>ship_graveyard|第五幕 / 野外|定义等级　37～38<br>下一站　献祭长堤<br>相关任务　一条船、瓶子里的信、被带走的人<br>具名敌人　「运签船长」<br>地图资源　wreckshore|
|[献祭长堤](../game/world/region_defs.gd)<br>causeway|第五幕 / 野外|定义等级　38～39<br>下一站　海床老城<br>相关任务　一条船、系布条的人、被带走的人<br>地图资源　causeway|
|[海床老城](../game/world/region_defs.gd)<br>seabed_city|第五幕 / 野外|定义等级　39～40<br>下一站　城主府 一楼<br>相关任务　更老的城<br>具名敌人　「老城的守潮人」<br>地图资源　seabed|
|[城主府 一楼](../game/world/region_defs.gd)<br>manor_1|第五幕 / 地牢|定义等级　40～41<br>下一站　城主府 二楼<br>相关任务　更老的城<br>地图资源　manor|
|[城主府 二楼](../game/world/region_defs.gd)<br>manor_2|第五幕 / 地牢|定义等级　40～41<br>下一站　城主府 三楼<br>相关任务　更老的城<br>地图资源　manor|
|[城主府 三楼](../game/world/region_defs.gd)<br>manor_3|第五幕 / 地牢|定义等级　41～41<br>下一站　潮汐祭台<br>相关任务　更老的城<br>具名敌人　「老管家」<br>地图资源　manor|
|[潮汐祭台](../game/world/region_defs.gd)<br>tide_altar|第五幕 / 固定|定义等级　42～42<br>首领　潮主奥德温 / tide_lord<br>相关任务　退潮<br>地图资源　fixed/tide_altar|
|[炉边驿](../game/world/region_defs.gd)<br>hearth|第六幕 / 城镇|下一站　雪线<br>地图资源　town/hearth|
|[雪线](../game/world/region_defs.gd)<br>snow_line|第六幕 / 野外|定义等级　43～44<br>下一站　炭窑坡<br>相关任务　上山<br>具名敌人　「最后一个下车的人」<br>地图资源　snowline|
|[炭窑坡](../game/world/region_defs.gd)<br>kiln_slope|第六幕 / 野外|定义等级　44～45<br>下一站　冻河磨坊<br>相关任务　火种、路标<br>具名敌人　「窑边冻住的樵夫」<br>地图资源　kilnslope|
|[冻河磨坊](../game/world/region_defs.gd)<br>frozen_mill|第六幕 / 野外|定义等级　45～46<br>下一站　冻湖<br>相关任务　火种<br>具名敌人　「取火人头目」<br>地图资源　frozenriver|
|[冻湖](../game/world/region_defs.gd)<br>frozen_lake|第六幕 / 野外|定义等级　46～47<br>下一站　狼道<br>首领　卡缅 / kamen<br>相关任务　向导的铃、路标、商队的账<br>具名敌人　「账房先生」<br>地图资源　frozenlake|
|[狼道](../game/world/region_defs.gd)<br>wolf_road|第六幕 / 野外|定义等级　47～48<br>下一站　风口<br>首领　白喉 / whitethroat<br>相关任务　狼道<br>具名敌人　「独眼」<br>地图资源　wolfroad|
|[风口](../game/world/region_defs.gd)<br>wind_gap|第六幕 / 野外|定义等级　48～49<br>下一站　冰瀑栈道<br>支路　冰洞温泉<br>相关任务　猎人小屋、路标<br>具名敌人　「守风口的人」<br>地图资源　windgap|
|[冰瀑栈道](../game/world/region_defs.gd)<br>ice_falls|第六幕 / 野外|定义等级　49～50<br>下一站　半山雪坳<br>相关任务　冰里的人、窗口<br>具名敌人　「提空灯笼的人」<br>地图资源　icefall|
|[半山雪坳](../game/world/region_defs.gd)<br>snow_hollow|第六幕 / 野外|定义等级　50～51<br>下一站　避风屋<br>相关任务　窗口<br>具名敌人　「往回走的人」<br>地图资源　snowhollow|
|[避风屋](../game/world/region_defs.gd)<br>shelter|第六幕 / 固定|定义等级　52～52<br>首领　向导瓦西里 / vasily<br>相关任务　天亮<br>地图资源　fixed/shelter|
|[长夜酒馆](../game/world/region_defs.gd)<br>night_tavern|第七幕 / 城镇|地图资源　town/night_tavern|
|[焦土](../game/world/region_defs.gd)<br>act7_scorched|第七幕 / 首领战|定义等级　55～55<br>首领　火焰恶魔 / fire_demon<br>地图资源　scorched_land|
|[浅水滩](../game/world/region_defs.gd)<br>act7_shallows|第七幕 / 首领战|定义等级　56～56<br>首领　水魔王 / water_lord<br>地图资源　basin|
|[古战场](../game/world/region_defs.gd)<br>act7_battlefield|第七幕 / 首领战|定义等级　57～57<br>首领　古代狂战士 / ancient_berserker<br>地图资源　ancient_field|
|[献祭坛](../game/world/region_defs.gd)<br>act7_altar|第七幕 / 首领战|定义等级　58～58<br>首领　邪恶术士 / evil_warlock<br>地图资源　sacrifice_altar|
|[冰湖](../game/world/region_defs.gd)<br>act7_icelake|第七幕 / 首领战|定义等级　59～59<br>首领　冰魔 / ice_demon<br>地图资源　ice_lake|
|[瘟疫之地](../game/world/region_defs.gd)<br>act7_plague|第七幕 / 首领战|定义等级　60～60<br>首领　瘟疫法师 / plague_mage<br>地图资源　plague_land|
|[白骨王宫](../game/world/region_defs.gd)<br>act7_bone_palace|第七幕 / 首领战|定义等级　61～61<br>首领　堕落的国王保罗 / fallen_king<br>地图资源　bone_palace|
|[小鬼地洞](../game/world/region_defs.gd)<br>imp_burrow|支线 / 地牢|定义等级　5～7<br>相关任务　走失的学徒<br>具名敌人　「鼠王」<br>地图资源　catacombs|
|[盗墓贼地道](../game/world/region_defs.gd)<br>robber_tunnel|支线 / 地牢|定义等级　11～12<br>相关任务　盗墓贼的账本<br>地图资源　catacombs|
|[古老陵墓 第 1 层](../game/world/region_defs.gd)<br>old_tomb_1|支线 / 地牢|定义等级　12～13<br>下一站　古老陵墓 第 2 层<br>相关任务　老兵的誓言<br>地图资源　catacombs|
|[古老陵墓 第 2 层](../game/world/region_defs.gd)<br>old_tomb_2|支线 / 地牢|定义等级　13～14<br>相关任务　塞拉菲娜的日记<br>具名敌人　「沉睡的领主」<br>地图资源　catacombs|
|[沉没礼拜堂](../game/world/region_defs.gd)<br>sunken_chapel|支线 / 地牢|定义等级　15～16<br>相关任务　塞拉菲娜的日记、第一个逃走的修女<br>地图资源　monastery|
|[蝙蝠深坑 第 1 层](../game/world/region_defs.gd)<br>bat_pit_1|支线 / 地牢|定义等级　16～17<br>下一站　蝙蝠深坑 第 2 层<br>地图资源　catacombs|
|[蝙蝠深坑 第 2 层](../game/world/region_defs.gd)<br>bat_pit_2|支线 / 地牢|定义等级　16～17<br>相关任务　清剿蝙蝠窝<br>地图资源　catacombs|
|[废弃钟楼 第 1 层](../game/world/region_defs.gd)<br>bell_tower_1|支线 / 地牢|定义等级　17～18<br>下一站　废弃钟楼 第 2 层<br>地图资源　monastery|
|[废弃钟楼 第 2 层](../game/world/region_defs.gd)<br>bell_tower_2|支线 / 地牢|定义等级　17～18<br>下一站　废弃钟楼 第 3 层<br>地图资源　monastery|
|[废弃钟楼 第 3 层](../game/world/region_defs.gd)<br>bell_tower_3|支线 / 地牢|定义等级　18～19<br>相关任务　沉默的钟、塞拉菲娜的日记<br>具名敌人　「敲钟人」<br>地图资源　monastery|
|[沉船墓场](../game/world/region_defs.gd)<br>wreck_yard|支线 / 野外|定义等级　20～21<br>相关任务　最后一箱货<br>具名敌人　「沉船的大副」<br>地图资源　mud_flats|
|[渔王冰窖](../game/world/region_defs.gd)<br>ice_cellar|支线 / 地牢|定义等级　22～23<br>相关任务　冰窖里的孩子<br>具名敌人　「冻住的守卫」<br>地图资源　waterway|
|[王立图书馆](../game/world/region_defs.gd)<br>royal_library|支线 / 地牢|定义等级　23～24<br>相关任务　烧毁的城志<br>具名敌人　「藏书官」<br>地图资源　palace|
|[名牌窖](../game/world/region_defs.gd)<br>tag_vault|支线 / 地牢|定义等级　25～26<br>相关任务　替班的人<br>具名敌人　「记名牌的人」<br>地图资源　mine|
|[黑曜洞窟](../game/world/region_defs.gd)<br>obsidian_cave|支线 / 野外|定义等级　26～27<br>相关任务　黑曜石的歌<br>具名敌人　「黑曜之牙」<br>地图资源　scorched|
|[守门人的墓](../game/world/region_defs.gd)<br>watcher_tomb|支线 / 地牢|定义等级　29～30<br>相关任务　守门人的名册<br>具名敌人　「第一任守门人」<br>地图资源　void_hall|
|[灯塔 塔脚礁石](../game/world/region_defs.gd)<br>lighthouse_1|支线 / 野外|定义等级　33～34<br>下一站　灯塔 塔身<br>地图资源　reef|
|[灯塔 塔身](../game/world/region_defs.gd)<br>lighthouse_2|支线 / 地牢|定义等级　34～34<br>下一站　灯塔 灯室<br>相关任务　守塔人的日志<br>地图资源　manor|
|[灯塔 灯室](../game/world/region_defs.gd)<br>lighthouse_3|支线 / 地牢|定义等级　35～35<br>相关任务　一条船<br>具名敌人　「守塔人的影子」<br>地图资源　manor|
|[冰洞温泉](../game/world/region_defs.gd)<br>ice_cave|支线 / 野外|定义等级　49～50<br>相关任务　路标、猎人的套索<br>地图资源　icecave|
|[门后](../game/world/region_defs.gd)<br>echo_beyond|回响 / 固定|定义等级　78～78<br>首领　暗黑之神 / dark_god<br>地图资源　fixed/gate_inside|
|[血之回响](../game/world/region_defs.gd)<br>echo_blood|回响 / 地牢|定义等级　78～78<br>下一站　圣堂的回响<br>地图资源　monastery|
|[圣堂的回响](../game/world/region_defs.gd)<br>echo_blood_core|回响 / 固定|定义等级　78～78<br>首领　血之女王 / blood_queen<br>地图资源　fixed/sanctum|
|[骨之回响](../game/world/region_defs.gd)<br>echo_bone|回响 / 地牢|定义等级　78～78<br>下一站　骨之圣所的回响<br>地图资源　palace|
|[骨之圣所的回响](../game/world/region_defs.gd)<br>echo_bone_core|回响 / 固定|定义等级　78～78<br>首领　骸骨君王 / bone_king<br>地图资源　fixed/bone_sanctum|
|[炉之回响](../game/world/region_defs.gd)<br>echo_fire|回响 / 地牢|定义等级　78～78<br>下一站　火之圣所的回响<br>地图资源　foundry|
|[火之圣所的回响](../game/world/region_defs.gd)<br>echo_fire_core|回响 / 固定|定义等级　78～78<br>首领　熔炉之主 / furnace_lord<br>地图资源　fixed/fire_sanctum|
|[门之回响](../game/world/region_defs.gd)<br>echo_gate|回响 / 野外|定义等级　78～78<br>首领　千面 / thousand_face<br>地图资源　abyss_cliff|

## 怪物与首领

|名称 / ID|分类|规则与参数|
|---|---|---|
|[深渊猎手](../game/actors/monsters/ai/skirmisher.gd)<br>abyss_hunter|常规与变体|提示　贴着地俯冲，咬中会麻痹，用范围攻击<br>数值　生命系数 0.8、速度 4.5、警戒 8、攻击比例 0.04<br>区域表引用　断崖栈道、门之回响、门前<br>行为脚本　skirmisher.gd|
|[深渊骑士](../game/actors/monsters/ai/charger.gd)<br>abyss_knight|精英|提示　冲到面前接一记砸地：躲开红线，再离开红圈<br>数值　生命系数 6、速度 2.25、警戒 9、攻击比例 0.1<br>区域表引用　断崖栈道、低语回廊<br>行为脚本　charger.gd|
|[祭坛恶魔](../game/actors/monsters/act7/altar_demon.gd)<br>altar_demon|第七幕|数值　生命系数 6、速度 0.8、警戒 100、攻击比例 0.18、间隔 2.2<br>行为脚本　altar_demon.gd|
|[古代狂战士](../game/actors/monsters/act7/ancient_berserker.gd)<br>ancient_berserker|第七幕|数值　生命系数 30、速度 1.5、警戒 100、攻击比例 0.12、间隔 1.8<br>区域表引用　古战场<br>行为脚本　ancient_berserker.gd|
|[铁砧](../game/actors/monsters/bosses/anvil_boss.gd)<br>anvil_boss|首领|数值　生命系数 20、速度 1.5、警戒 8、攻击比例 0.1、间隔 1.6<br>区域表引用　铸造厂外场<br>行为脚本　anvil_boss.gd|
|[藤壶卫兵](../game/actors/monsters/elites/barnacle_guard.gd)<br>barnacle_guard|精英|提示　站在水里盾会长回来：把它引到干地上打<br>数值　生命系数 4.5、速度 1.75、警戒 8、攻击比例 0.08<br>区域表引用　灯塔 塔脚礁石、灯塔 塔身、下城水巷、城主府 一楼、城主府 三楼、海床老城、沉船墓地、潮钟楼<br>行为脚本　barnacle_guard.gd|
|[藤壶射手](../game/actors/monsters/ai/ranged.gd)<br>barnacle_spitter|常规与变体|提示　远远吐藤壶，打中了会变慢<br>数值　生命系数 0.9、速度 2、警戒 9、攻击比例 0.07、间隔 2<br>区域表引用　灯塔 塔脚礁石、灯塔 塔身、灯塔 灯室、下城水巷、栈桥码头、海床老城、沉船墓地<br>行为脚本　ranged.gd|
|[墓穴蝙蝠](../game/actors/monsters/ai/skirmisher.gd)<br>bat|常规与变体|提示　飞得快、打一下就跑，用范围攻击<br>数值　生命系数 0.4、速度 4.5、警戒 8、攻击比例 0.025<br>区域表引用　蝙蝠深坑 第 1 层、蝙蝠深坑 第 2 层、地下墓穴 第 1 层、地下墓穴 第 2 层、地下墓穴 第 3 层、盗墓贼地道<br>行为脚本　skirmisher.gd|
|[风箱铁链](../game/actors/monsters/bosses/bellows_chain.gd)<br>bellows_chain|首领|提示　打断铁链，炉子就停一阵<br>数值　生命系数 1、速度 0、警戒 8<br>行为脚本　bellows_chain.gd|
|[爆燃矿工](../game/actors/monsters/ai/exploder.gd)<br>blast_miner|常规与变体|提示　背着炸药，死后炸开，打完快走开<br>数值　生命系数 1.2、速度 1.75、警戒 7、攻击比例 0.04、间隔 1.5<br>区域表引用　炉心、旧矿道、名牌窖<br>行为脚本　exploder.gd|
|[爆浆蟾](../game/actors/monsters/ai/exploder.gd)<br>bloat_toad|常规与变体|提示　死后炸开，还留一团毒雾，打完快走开<br>数值　生命系数 1.2、速度 1.5、警戒 7、攻击比例 0.04、间隔 1.5<br>区域表引用　渔王冰窖、淤泥河滩、王城水道、沉船墓场<br>行为脚本　exploder.gd|
|[胀尸](../game/actors/monsters/ai/exploder.gd)<br>bloated_corpse|常规与变体|提示　炸得更大，远远地打<br>数值　生命系数 1.6、速度 1.5、警戒 7、攻击比例 0.04、间隔 1.5<br>区域表引用　蝙蝠深坑 第 2 层、地下墓穴 第 1 层、地下墓穴 第 2 层、地下墓穴 第 3 层<br>行为脚本　exploder.gd|
|[血誓骑士](../game/actors/monsters/ai/charger.gd)<br>blood_knight|常规与变体|提示　直线冲锋，撞到墙会晕<br>数值　生命系数 1.6、速度 2.25、警戒 9、攻击比例 0.05<br>区域表引用　废弃钟楼 第 1 层、废弃钟楼 第 2 层、废弃钟楼 第 3 层、修道院外庭、血之回响、修道院 第 1 层、修道院 第 2 层<br>行为脚本　charger.gd|
|[血圣骑士](../game/actors/monsters/ai/charger.gd)<br>blood_paladin|常规与变体|提示　冲锋更快更频繁，又更耐打<br>数值　生命系数 2.4、速度 2.25、警戒 9、攻击比例 0.05<br>区域表引用　废弃钟楼 第 3 层、血之回响、修道院 第 2 层<br>行为脚本　charger.gd|
|[血之女王](../game/actors/monsters/bosses/blood_queen.gd)<br>blood_queen|首领|数值　生命系数 30、速度 2.5、警戒 8、攻击比例 0.14<br>区域表引用　圣堂的回响、圣堂<br>行为脚本　blood_queen.gd|
|[血萨满](../game/actors/monsters/ai/reviver.gd)<br>blood_shaman|常规与变体|提示　一次能复活好几只小鬼，火球更疼<br>数值　生命系数 1、速度 2、警戒 8、攻击比例 0.07、间隔 2.5<br>区域表引用　枯骨丘陵、小鬼地洞<br>行为脚本　reviver.gd|
|[沼泽巫婆](../game/actors/monsters/ai/caster.gd)<br>bog_witch|常规与变体|提示　在你脚下放毒池，贴近了她会闪走<br>数值　生命系数 1、速度 1.75、警戒 8、攻击比例 0.08、间隔 2<br>区域表引用　运河区<br>行为脚本　caster.gd|
|[沼泽浮尸](../game/actors/monsters/ai/melee.gd)<br>bog_zombie|常规与变体|提示　死后留下一团毒雾，别站在里面<br>数值　生命系数 2.5、速度 1.25、警戒 6、攻击比例 0.05、间隔 1.4<br>区域表引用　灰雾沼泽、沉没礼拜堂<br>行为脚本　melee.gd|
|[骨牢](../game/actors/monsters/bosses/bone_cage.gd)<br>bone_cage|首领|提示　被关住了：打碎它才能走<br>数值　生命系数 1、速度 0、警戒 8<br>行为脚本　bone_cage.gd|
|[骨弩手](../game/actors/monsters/ai/ranged.gd)<br>bone_crossbow|常规与变体|提示　骨箭无视格挡，只能躲开<br>数值　生命系数 0.9、速度 2.25、警戒 9、攻击比例 0.08、间隔 2<br>区域表引用　运河区、内城、外城废街、王立图书馆<br>行为脚本　ranged.gd|
|[骨甲卫兵](../game/actors/monsters/ai/melee.gd)<br>bone_guard|常规与变体|提示　骨甲很厚，推不动，慢慢磨<br>数值　生命系数 2.2、速度 2、警戒 8、攻击比例 0.06、间隔 1.2<br>区域表引用　修道院外庭、修道院 第 1 层<br>行为脚本　melee.gd|
|[骨豺](../game/actors/monsters/ai/charger.gd)<br>bone_jackal|常规与变体|提示　成群冲锋，冲得更远更快<br>数值　生命系数 0.6、速度 3.75、警戒 8、攻击比例 0.04<br>区域表引用　枯骨丘陵、盗墓贼地道<br>行为脚本　charger.gd|
|[骸骨君王](../game/actors/monsters/bosses/bone_king.gd)<br>bone_king|首领|数值　生命系数 30、速度 1.75、警戒 8、攻击比例 0.16<br>区域表引用　骨之圣所、骨之圣所的回响<br>行为脚本　bone_king.gd|
|[骸骨骑士](../game/actors/monsters/ai/charger.gd)<br>bone_rider|常规与变体|提示　红线亮起就要冲过来，往旁边躲，撞墙会晕<br>数值　生命系数 2、速度 2.75、警戒 9、攻击比例 0.05<br>区域表引用　骨之回响、门之回响、门前、内城、古战场、旧闸房、王宫<br>行为脚本　charger.gd|
|[骨书记](../game/actors/monsters/ai/reviver.gd)<br>bone_scribe|常规与变体|提示　念名册复活同伴，打它能打断<br>数值　生命系数 1.1、速度 1.75、警戒 8、攻击比例 0.06、间隔 2.5<br>区域表引用　血之回响、骨之回响、内城、王宫、王立图书馆<br>行为脚本　reviver.gd|
|[骸骨近卫长](../game/actors/monsters/ai/charger.gd)<br>bone_warden|精英|提示　又硬又能冲，看到红线就躲，撞墙时上去打<br>数值　生命系数 6、速度 2.25、警戒 9、攻击比例 0.1<br>区域表引用　骨之回响、内城、王宫、王立图书馆<br>行为脚本　charger.gd|
|[骨巫](../game/actors/monsters/ai/reviver.gd)<br>bone_witch|常规与变体|提示　一次复活一片，先杀她<br>数值　生命系数 1.1、速度 1.75、警戒 8、攻击比例 0.06、间隔 2.5<br>区域表引用　灰雾沼泽、古老陵墓 第 1 层、古老陵墓 第 2 层<br>行为脚本　reviver.gd|
|[墓穴巨兽](../game/actors/monsters/ai/heavy.gd)<br>brute|精英|提示　大招前地上有预警，打完会喘一会儿<br>数值　生命系数 6、速度 1.25、警戒 6<br>区域表引用　蝙蝠深坑 第 1 层、蝙蝠深坑 第 2 层、地下墓穴 第 1 层、地下墓穴 第 2 层、地下墓穴 第 3 层、灰雾沼泽、盗墓贼地道<br>行为脚本　heavy.gd|
|[灼喉](../game/actors/monsters/bosses/burn_throat.gd)<br>burn_throat|首领|数值　生命系数 20、速度 1.75、警戒 8、攻击比例 0.1、间隔 1.6<br>区域表引用　灼喉裂谷<br>行为脚本　burn_throat.gd|
|[燃烧弓手](../game/actors/monsters/ai/ranged.gd)<br>burning_archer|常规与变体|提示　一次射三支箭，横着走躲开<br>数值　生命系数 0.9、速度 2.25、警戒 9、攻击比例 0.07、间隔 1.8<br>区域表引用　地下墓穴 第 3 层、墓地、古老陵墓 第 2 层<br>行为脚本　ranged.gd|
|[领驼人](../game/actors/monsters/elites/caravan_leader.gd)<br>caravan_leader|精英|提示　号角一响，一排驮骡冲过来：看红线，往线中间的空当里躲<br>数值　生命系数 4、速度 2、警戒 9、攻击比例 0.07、间隔 1.3<br>区域表引用　冻湖<br>行为脚本　caravan_leader.gd|
|[腐尸](../game/actors/monsters/ai/exploder.gd)<br>corpse|常规与变体|提示　死后会爆炸，杀完快走开<br>数值　生命系数 1.2、速度 1.5、警戒 7、攻击比例 0.04、间隔 1.5<br>区域表引用　蝙蝠深坑 第 1 层、蝙蝠深坑 第 2 层、地下墓穴 第 1 层、地下墓穴 第 2 层、地下墓穴 第 3 层、灰雾沼泽、盗墓贼地道、沉没礼拜堂<br>行为脚本　exploder.gd|
|[寒鸦群](../game/actors/monsters/ai/skirmisher.gd)<br>crow_flock|常规与变体|提示　一群俯冲，啄一下就飞，用范围攻击<br>数值　生命系数 0.5、速度 4.25、警戒 9、攻击比例 0.025<br>区域表引用　冰洞温泉、冰瀑栈道、炭窑坡、风口、狼道<br>行为脚本　skirmisher.gd|
|[墓穴食尸鬼](../game/actors/monsters/ai/melee.gd)<br>crypt_ghoul|常规与变体|提示　比僵尸快得多，别让它贴身<br>数值　生命系数 1.8、速度 2.5、警戒 6、攻击比例 0.055、间隔 1<br>区域表引用　地下墓穴 第 1 层、地下墓穴 第 2 层、地下墓穴 第 3 层、盗墓贼地道<br>行为脚本　melee.gd|
|[暗黑之神](../game/actors/monsters/bosses/dark_god.gd)<br>dark_god|首领|数值　生命系数 40、速度 0、警戒 8<br>区域表引用　门后、门里<br>行为脚本　dark_god.gd|
|[溺钩](../game/actors/monsters/bosses/drown_hook.gd)<br>drown_hook|首领|数值　生命系数 20、速度 2、警戒 8、攻击比例 0.1、间隔 1.6<br>区域表引用　溺钩泥沟<br>行为脚本　drown_hook.gd|
|[溺亡者](../game/actors/monsters/ai/melee.gd)<br>drowned|常规与变体|提示　又慢又耐打，被抓到会变慢<br>数值　生命系数 2.8、速度 1.25、警戒 6、攻击比例 0.05、间隔 1.4<br>区域表引用　运河区、骨之回响、溺钩泥沟、渔王冰窖、淤泥河滩、旧闸房、外城废街、王城水道、沉船墓场<br>行为脚本　melee.gd|
|[溺亡军士](../game/actors/monsters/elites/overseer.gd)<br>drowned_sergeant|精英|提示　吼一声让附近的沉城族加速，优先击杀<br>数值　生命系数 5、速度 1.75、警戒 8、攻击比例 0.07、间隔 1.4<br>区域表引用　运河区、骨之回响、溺钩泥沟、内城、淤泥河滩、旧闸房、外城废街、沉船墓场<br>行为脚本　overseer.gd|
|[余烬蝠](../game/actors/monsters/ai/skirmisher.gd)<br>ember_bat|常规与变体|提示　飞着俯冲，咬人会点燃，用范围攻击<br>数值　生命系数 0.5、速度 4.5、警戒 8、攻击比例 0.02<br>区域表引用　灰雪坡、炉心、黑曜洞窟<br>行为脚本　skirmisher.gd|
|[邪恶术士](../game/actors/monsters/act7/evil_warlock.gd)<br>evil_warlock|第七幕|数值　生命系数 30、速度 1.3、警戒 100、攻击比例 0.07、间隔 2.4<br>区域表引用　献祭坛<br>行为脚本　evil_warlock.gd|
|[千面](../game/actors/monsters/bosses/face_decoy.gd)<br>face_decoy|首领|数值　生命系数 1、速度 1.75、警戒 8、攻击比例 0、间隔 1.6<br>行为脚本　face_decoy.gd|
|[堕落的国王保罗](../game/actors/monsters/act7/fallen_king.gd)<br>fallen_king|第七幕|数值　生命系数 30、速度 1.3、警戒 100、攻击比例 0.12、间隔 1.6<br>区域表引用　白骨王宫<br>行为脚本　fallen_king.gd|
|[火焰恶魔](../game/actors/monsters/act7/fire_demon.gd)<br>fire_demon|第七幕|数值　生命系数 30、速度 1.6、警戒 100、攻击比例 0.1、间隔 1.6<br>元素倍率　{"cold":2.0,"fire":0.2}<br>区域表引用　焦土<br>行为脚本　fire_demon.gd|
|[灭火人](../game/actors/monsters/elites/fire_douser.gd)<br>fire_douser|精英|提示　他身边的火全暗、光圈缩得飞快：先打他，别在他身边点火<br>数值　生命系数 4.5、速度 1.8、警戒 8、攻击比例 0.08、间隔 1.4<br>区域表引用　狼道<br>行为脚本　fire_douser.gd|
|[取火人](../game/actors/monsters/ai/fire_taker.gd)<br>fire_taker|常规与变体|提示　提着空灯笼的商队伙计，会跑去把点着的火装走；杀了掉火种，灯笼里有火的掉得更多<br>数值　生命系数 1、速度 2.6、警戒 7、攻击比例 0.05、间隔 1.3<br>区域表引用　冻河磨坊、冰瀑栈道、炭窑坡、风口<br>行为脚本　fire_taker.gd|
|[鱼贩](../game/actors/monsters/elites/overseer.gd)<br>fishmonger|常规与变体|提示　死了还在喊价：喊一声，身边的怪变快、不怕打，先杀它<br>数值　生命系数 1.4、速度 2.25、警戒 8、攻击比例 0.05、间隔 1.2<br>区域表引用　渔市、城主府 一楼、城主府 二楼、城主府 三楼、海床老城<br>行为脚本　overseer.gd|
|[火焰弓手](../game/actors/monsters/ai/ranged.gd)<br>flame_archer|常规与变体|提示　火箭落地还会烧一阵，别站在火里<br>数值　生命系数 0.9、速度 2.25、警戒 9、攻击比例 0.08、间隔 2<br>区域表引用　炉之回响、铸造大厅、铸造厂外场、熔渣海<br>行为脚本　ranged.gd|
|[火焰术士](../game/actors/monsters/ai/caster.gd)<br>flame_caster|常规与变体|提示　在你脚下放火圈，贴近了会闪走<br>数值　生命系数 1、速度 1.75、警戒 8、攻击比例 0.08、间隔 2<br>区域表引用　熔渣海<br>行为脚本　caster.gd|
|[寒霜骷髅](../game/actors/monsters/ai/melee.gd)<br>frost_skeleton|常规与变体|提示　被它打中会变慢，别让它贴身<br>数值　生命系数 1.2、速度 2.5、警戒 8、攻击比例 0.05、间隔 1.2<br>区域表引用　地下墓穴 第 3 层<br>行为脚本　melee.gd|
|[冻僵的旅人](../game/actors/monsters/ai/melee.gd)<br>frozen_traveler|常规与变体|提示　又慢又硬，伸着手要抱人：被它打中光圈缩一截<br>数值　生命系数 2.4、速度 1.2、警戒 6、攻击比例 0.05、间隔 1.5<br>区域表引用　冻湖、冻河磨坊、冰瀑栈道、炭窑坡、半山雪坳、雪线、风口<br>行为脚本　melee.gd|
|[熔炉之主](../game/actors/monsters/bosses/furnace_lord.gd)<br>furnace_lord|首领|数值　生命系数 30、速度 0、警戒 8、攻击比例 0.16<br>区域表引用　火之圣所的回响、火之圣所、铸造大厅<br>行为脚本　furnace_lord.gd|
|[掘墓人](../game/actors/monsters/bosses/gravedigger.gd)<br>gravedigger|首领|数值　生命系数 20、速度 2、警戒 8、攻击比例 0.07<br>区域表引用　掘墓人墓园<br>行为脚本　gravedigger.gd|
|[海鸥群](../game/actors/monsters/ai/skirmisher.gd)<br>gull_flock|常规与变体|提示　一群俯冲，啄一下就飞，用范围攻击<br>数值　生命系数 0.5、速度 4.25、警戒 9、攻击比例 0.025<br>区域表引用　灯塔 塔脚礁石、下城水巷、栈桥码头、礁石滩、海床老城、潮钟楼<br>行为脚本　skirmisher.gd|
|[地狱犬](../game/actors/monsters/ai/charger.gd)<br>hell_hound|常规与变体|提示　直线冲撞，路上留一条火痕，往旁边躲<br>数值　生命系数 1、速度 3.25、警戒 8、攻击比例 0.04<br>区域表引用　炉之回响、铸造大厅、炉心、黑曜洞窟、熔渣海<br>行为脚本　charger.gd|
|[咒术修女](../game/actors/monsters/ai/caster.gd)<br>hex_nun|常规与变体|提示　血池更大、留得更久，别站在里面<br>数值　生命系数 1.1、速度 1.75、警戒 8、攻击比例 0.08、间隔 2<br>区域表引用　废弃钟楼 第 2 层、废弃钟楼 第 3 层、血之回响、修道院 第 1 层、修道院 第 2 层<br>行为脚本　caster.gd|
|[空壳守门人](../game/actors/monsters/ai/melee.gd)<br>hollow_watcher|常规与变体|提示　又慢又硬，守了一千年的人，里面已经空了<br>数值　生命系数 2.6、速度 1.5、警戒 7、攻击比例 0.06、间隔 1.4<br>区域表引用　门之回响、门前、古战场、守门人的墓、低语回廊<br>行为脚本　melee.gd|
|[食尸犬](../game/actors/monsters/ai/charger.gd)<br>hound|常规与变体|提示　绕着你转，红线亮起就要冲锋，往旁边躲<br>数值　生命系数 0.8、速度 3、警戒 8、攻击比例 0.04<br>区域表引用　枯骨丘陵、墓地、血色荒野<br>行为脚本　charger.gd|
|[冰棺](../game/actors/monsters/elites/ice_coffin.gd)<br>ice_coffin|精英|提示　打冰没多少用：把它引到点着的火堆旁边，冰化开了里面的人才出来<br>数值　生命系数 4、速度 0.9、警戒 8、攻击比例 0.08、间隔 1.6<br>行为脚本　ice_coffin.gd|
|[冰魔](../game/actors/monsters/act7/ice_demon.gd)<br>ice_demon|第七幕|数值　生命系数 30、速度 1.4、警戒 100、攻击比例 0.12、间隔 1.8<br>元素倍率　{"cold":0.2,"fire":2.0}<br>区域表引用　冰湖<br>行为脚本　ice_demon.gd|
|[冰锥投手](../game/actors/monsters/ai/ranged.gd)<br>icicle_thrower|常规与变体|提示　远远扔冰凌，打中了会变慢<br>数值　生命系数 0.9、速度 2.2、警戒 9、攻击比例 0.07、间隔 2<br>区域表引用　冻湖、冻河磨坊、冰洞温泉、冰瀑栈道、风口<br>行为脚本　ranged.gd|
|[小鬼](../game/actors/monsters/ai/swarm.gd)<br>imp|常规与变体|提示　成群出现，杀掉几只其余的会吓跑<br>数值　生命系数 0.5、速度 3.5、警戒 8、攻击比例 0.03、间隔 0.9<br>区域表引用　枯骨丘陵、小鬼地洞、獠牙巢穴、血色荒野<br>行为脚本　swarm.gd|
|[恶魔监工](../game/actors/monsters/elites/overseer.gd)<br>imp_overseer|精英|提示　吼一声让附近的恶魔加速，优先击杀<br>数值　生命系数 4、速度 2.5、警戒 8、攻击比例 0.07、间隔 1.3<br>区域表引用　枯骨丘陵、小鬼地洞、獠牙巢穴、血色荒野<br>行为脚本　overseer.gd|
|[小鬼萨满](../game/actors/monsters/ai/reviver.gd)<br>imp_shaman|常规与变体|提示　会复活死掉的小鬼，先杀它<br>数值　生命系数 0.8、速度 2、警戒 8、攻击比例 0.06、间隔 2.5<br>区域表引用　枯骨丘陵、小鬼地洞、血色荒野<br>行为脚本　reviver.gd|
|[铁颚](../game/actors/monsters/bosses/iron_jaw.gd)<br>iron_jaw|首领|数值　生命系数 20、速度 1.25、警戒 8、攻击比例 0.1、间隔 1.5<br>区域表引用　旧闸房<br>行为脚本　iron_jaw.gd|
|[铸铁骑士](../game/actors/monsters/ai/charger.gd)<br>iron_knight|精英|提示　又硬又能冲，看到红线就躲，撞墙时上去打<br>数值　生命系数 6、速度 2.25、警戒 9、攻击比例 0.1<br>区域表引用　门之回响、炉心、门前、黑曜洞窟、古战场、熔渣海<br>行为脚本　charger.gd|
|[水母](../game/actors/monsters/ai/drifter.gd)<br>jellyfish|常规与变体|提示　只在淹着的水里漂；退潮后留在原地，碰到会被麻住<br>数值　生命系数 0.6、速度 1.25、警戒 6、攻击比例 0.05<br>行为脚本　drifter.gd|
|[卡缅](../game/actors/monsters/bosses/kamen.gd)<br>kamen|首领|数值　生命系数 20、速度 0、警戒 8、攻击比例 0.1、间隔 1.8<br>区域表引用　冻湖<br>行为脚本　kamen.gd|
|[国王的躯干](../game/actors/monsters/act7/king_part.gd)<br>king_body|第七幕|数值　生命系数 2、速度 0、警戒 100<br>行为脚本　king_part.gd|
|[国王的握刀手](../game/actors/monsters/act7/king_part.gd)<br>king_hand|第七幕|数值　生命系数 2、速度 1.6、警戒 100、攻击比例 0.1、间隔 1.4<br>行为脚本　king_part.gd|
|[国王的头颅](../game/actors/monsters/act7/king_part.gd)<br>king_head|第七幕|数值　生命系数 2、速度 0、警戒 100<br>行为脚本　king_part.gd|
|[国王的双腿](../game/actors/monsters/act7/king_part.gd)<br>king_legs|第七幕|数值　生命系数 2、速度 0、警戒 100<br>行为脚本　king_part.gd|
|[熔岩巨人](../game/actors/monsters/ai/heavy.gd)<br>lava_giant|精英|提示　砸地后裂开一圈火线，跑远一点，打完它会喘一会儿<br>数值　生命系数 6.5、速度 1、警戒 6<br>区域表引用　炉之回响、铸造大厅、古战场、旧矿道、名牌窖<br>行为脚本　heavy.gd|
|[熔岩小鬼](../game/actors/monsters/ai/swarm.gd)<br>lava_imp|常规与变体|提示　成群冲上来，杀掉几只其余的会吓跑<br>数值　生命系数 0.6、速度 3.5、警戒 8、攻击比例 0.03、间隔 0.9<br>区域表引用　灰雪坡、灼喉裂谷、铸造厂外场<br>行为脚本　swarm.gd|
|[熔岩虫](../game/actors/monsters/ai/burrower.gd)<br>lava_worm|常规与变体|提示　地面拱起来就要小心，看到红圈马上走开<br>数值　生命系数 1.2、速度 1.75、警戒 7、攻击比例 0.05、间隔 1.2<br>区域表引用　灼喉裂谷、黑曜洞窟、旧矿道、名牌窖<br>行为脚本　burrower.gd|
|[潮签手](../game/actors/monsters/ai/caster.gd)<br>lot_caller|精英|提示　拿签点名一块地方：脚下一圈亮起，过一会儿涌出水柱，快走开<br>数值　生命系数 4.5、速度 1.75、警戒 8、攻击比例 0.08、间隔 1.8<br>区域表引用　灯塔 灯室、下城水巷、栈桥码头、盐场<br>行为脚本　caster.gd|
|[潜水鬼](../game/actors/monsters/ai/lurker.gd)<br>lurker|常规与变体|提示　水边冒气泡要小心，看到红圈马上走开<br>数值　生命系数 1、速度 2.75、警戒 7、攻击比例 0.05、间隔 1.1<br>区域表引用　运河区、溺钩泥沟、淤泥河滩、沉船墓场<br>行为脚本　lurker.gd|
|[殉道者](../game/actors/monsters/ai/swarm.gd)<br>martyr|常规与变体|提示　死后会自爆，杀完马上走开<br>数值　生命系数 0.7、速度 3.25、警戒 8、攻击比例 0.035、间隔 0.8<br>区域表引用　废弃钟楼 第 1 层、废弃钟楼 第 2 层、废弃钟楼 第 3 层、血之回响、修道院 第 2 层<br>行为脚本　swarm.gd|
|[泥沼小鬼](../game/actors/monsters/ai/swarm.gd)<br>mud_imp|常规与变体|提示　成群冲上来，杀掉几只其余的会吓跑<br>数值　生命系数 0.6、速度 3.5、警戒 8、攻击比例 0.03、间隔 0.9<br>区域表引用　淤泥河滩<br>行为脚本　swarm.gd|
|[血誓修女](../game/actors/monsters/ai/caster.gd)<br>nun|常规与变体|提示　脚下的血池会伤人、给怪回血，把怪引出来<br>数值　生命系数 0.9、速度 1.75、警戒 8、攻击比例 0.08、间隔 2<br>区域表引用　废弃钟楼 第 2 层、废弃钟楼 第 3 层、修道院外庭、血之回响、修道院 第 1 层、修道院 第 2 层、沉没礼拜堂<br>行为脚本　caster.gd|
|[血誓修女长](../game/actors/monsters/elites/matron.gd)<br>nun_matron|精英|提示　会献祭同伴给自己回血，先清掉小怪<br>数值　生命系数 4.5、速度 1.75、警戒 8、攻击比例 0.1、间隔 2<br>区域表引用　废弃钟楼 第 1 层、废弃钟楼 第 2 层、废弃钟楼 第 3 层、修道院外庭、血之回响、修道院 第 1 层、修道院 第 2 层、沉没礼拜堂<br>行为脚本　matron.gd|
|[驮骡](../game/actors/monsters/ai/charger.gd)<br>pack_mule|常规与变体|提示　红线亮起就冲过来，往旁边躲；背上的货箱撞碎了掉金币<br>数值　生命系数 1.4、速度 2.6、警戒 8、攻击比例 0.04<br>区域表引用　冻湖、风口<br>行为脚本　charger.gd|
|[瘟疫犬](../game/actors/monsters/ai/charger.gd)<br>plague_hound|常规与变体|提示　咬人带毒，中毒会一直掉血<br>数值　生命系数 0.9、速度 3、警戒 8、攻击比例 0.035<br>区域表引用　灰雾沼泽<br>行为脚本　charger.gd|
|[瘟疫法师](../game/actors/monsters/act7/plague_mage.gd)<br>plague_mage|第七幕|数值　生命系数 30、速度 1.3、警戒 100、攻击比例 0.08、间隔 2.2<br>区域表引用　瘟疫之地<br>行为脚本　plague_mage.gd|
|[瘟疫僵尸](../game/actors/monsters/act7/plague_zombie.gd)<br>plague_zombie|第七幕|数值　生命系数 0.8、速度 8、警戒 100、攻击比例 0.05、间隔 1.4<br>行为脚本　plague_zombie.gd|
|[肉瘤](../game/actors/monsters/bosses/pustule.gd)<br>pustule|首领|数值　生命系数 0.8、速度 0、警戒 8<br>行为脚本　pustule.gd|
|[红角小鬼](../game/actors/monsters/ai/swarm.gd)<br>red_imp|常规与变体|提示　看到它往后一缩，就是要扑过来了<br>数值　生命系数 0.9、速度 3.6、警戒 8、攻击比例 0.035、间隔 0.9<br>区域表引用　枯骨丘陵、小鬼地洞<br>行为脚本　swarm.gd|
|[雷裂虫](../game/actors/monsters/ai/exploder.gd)<br>rift_worm|常规与变体|提示　死后炸开，地上留一圈电，打完快走开<br>数值　生命系数 1.2、速度 1.75、警戒 7、攻击比例 0.04、间隔 1.5<br>区域表引用　门前、低语回廊<br>行为脚本　exploder.gd|
|[腐蝇群](../game/actors/monsters/ai/skirmisher.gd)<br>rot_flies|常规与变体|提示　飞着俯冲，叮人带毒，用范围攻击<br>数值　生命系数 0.5、速度 4、警戒 8、攻击比例 0.02<br>区域表引用　渔王冰窖、外城废街、王城水道<br>行为脚本　skirmisher.gd|
|[溃腐之母](../game/actors/monsters/bosses/rot_mother.gd)<br>rot_mother|首领|数值　生命系数 20、速度 0、警戒 8<br>区域表引用　地下墓穴 第 3 层<br>行为脚本　rot_mother.gd|
|[骸骨近卫](../game/actors/monsters/ai/melee.gd)<br>royal_guard|常规与变体|提示　王宫的卫兵，骨头很硬，推不太动<br>数值　生命系数 2、速度 2.25、警戒 8、攻击比例 0.06、间隔 1.1<br>区域表引用　血之回响、骨之回响、内城、王宫、王立图书馆<br>行为脚本　melee.gd|
|[盐尸](../game/actors/monsters/ai/melee.gd)<br>salt_corpse|常规与变体|提示　被腌过的献祭者，又慢又硬；死后留一摊湿盐，踩上去很慢<br>数值　生命系数 2.8、速度 1.25、警戒 6、攻击比例 0.05、间隔 1.4<br>区域表引用　献祭长堤、灯塔 灯室、下城水巷、城主府 一楼、城主府 二楼、城主府 三楼、栈桥码头、盐场、海床老城<br>行为脚本　melee.gd|
|[盐婆](../game/actors/monsters/bosses/salt_hag.gd)<br>salt_hag|首领|数值　生命系数 20、速度 1.25、警戒 8、攻击比例 0.1、间隔 1.6<br>区域表引用　盐场<br>行为脚本　salt_hag.gd|
|[虚影](../game/actors/monsters/ai/phantom.gd)<br>shade|常规与变体|提示　会分成几个，发虚、没影子的是假的；打中真身，别的都散<br>数值　生命系数 1.4、速度 2.5、警戒 8、攻击比例 0.05、间隔 1.3<br>区域表引用　断崖栈道、炉之回响、门之回响、门前、古战场、守门人的墓、低语回廊<br>行为脚本　phantom.gd|
|[虚影](../game/actors/monsters/ai/phantom_decoy.gd)<br>shade_decoy|常规与变体|数值　生命系数 1、速度 2.5、警戒 8、攻击比例 0、间隔 1.3<br>行为脚本　phantom_decoy.gd|
|[骷髅战士](../game/actors/monsters/ai/melee.gd)<br>skeleton|常规与变体|提示　散架后能被复活，残骸消失前小心<br>数值　生命系数 1、速度 2.5、警戒 8、攻击比例 0.05、间隔 1.2<br>区域表引用　地下墓穴 第 1 层、地下墓穴 第 2 层、地下墓穴 第 3 层、修道院外庭、掘墓人墓园、墓地、修道院 第 1 层、修道院 第 2 层、古老陵墓 第 1 层、古老陵墓 第 2 层<br>行为脚本　melee.gd|
|[骷髅弓手](../game/actors/monsters/ai/ranged.gd)<br>skeleton_archer|常规与变体|提示　站在远处放箭，贴上去就好打<br>数值　生命系数 0.7、速度 2.25、警戒 9、攻击比例 0.07、间隔 1.8<br>区域表引用　地下墓穴 第 1 层、地下墓穴 第 2 层、地下墓穴 第 3 层、修道院外庭、掘墓人墓园、墓地、修道院 第 1 层、古老陵墓 第 1 层、古老陵墓 第 2 层<br>行为脚本　ranged.gd|
|[骷髅队长](../game/actors/monsters/elites/captain.gd)<br>skeleton_captain|精英|提示　举盾时正面打不动，绕到侧面<br>数值　生命系数 5、速度 2、警戒 8、攻击比例 0.07、间隔 1.3<br>区域表引用　掘墓人墓园、墓地、古老陵墓 第 1 层、古老陵墓 第 2 层<br>行为脚本　captain.gd|
|[炉渣魔像](../game/actors/monsters/ai/melee.gd)<br>slag_golem|常规与变体|提示　又慢又耐打，打碎后地上会烧起来<br>数值　生命系数 2.8、速度 1.25、警戒 6、攻击比例 0.05、间隔 1.4<br>区域表引用　炉之回响、铸造大厅、铸造厂外场、炉心、旧矿道、名牌窖<br>行为脚本　melee.gd|
|[炉渣监工](../game/actors/monsters/elites/overseer.gd)<br>slag_overseer|精英|提示　吼一声让附近的炉烬族加速，优先击杀<br>数值　生命系数 4.5、速度 2.5、警戒 8、攻击比例 0.07、间隔 1.3<br>区域表引用　灰雪坡、灼喉裂谷、铸造厂外场<br>行为脚本　overseer.gd|
|[雪狼](../game/actors/monsters/ai/snow_wolf.gd)<br>snow_wolf|常规与变体|提示　一群绕着咬，杀掉几只其余的会跑<br>数值　生命系数 0.6、速度 4、警戒 9、攻击比例 0.035、间隔 0.9<br>区域表引用　冻河磨坊、半山雪坳、雪线、风口、狼道<br>行为脚本　snow_wolf.gd|
|[烧炉祭司](../game/actors/monsters/ai/reviver.gd)<br>stoker_priest|常规与变体|提示　把残骸重新烧起来，打它能打断<br>数值　生命系数 1.1、速度 1.75、警戒 8、攻击比例 0.06、间隔 2.5<br>区域表引用　炉之回响、铸造大厅、铸造厂外场、名牌窖<br>行为脚本　reviver.gd|
|[沉甲巨像](../game/actors/monsters/ai/heavy.gd)<br>sunken_colossus|精英|提示　砸地后冲出一圈水波，跑远一点，打完它会喘一会儿<br>数值　生命系数 6.5、速度 1、警戒 6<br>区域表引用　门之回响、门前、渔王冰窖、古战场、王城水道<br>行为脚本　heavy.gd|
|[千面](../game/actors/monsters/bosses/thousand_face.gd)<br>thousand_face|首领|数值　生命系数 24、速度 1.75、警戒 8、攻击比例 0.1、间隔 1.6<br>区域表引用　门之回响、古战场<br>行为脚本　thousand_face.gd|
|[报潮人埃里克](../game/actors/monsters/bosses/tide_caller.gd)<br>tide_caller|首领|数值　生命系数 22、速度 1.75、警戒 8、攻击比例 0.1、间隔 1.6<br>区域表引用　潮钟楼<br>行为脚本　tide_caller.gd|
|[拾潮蟹](../game/actors/monsters/ai/swarm.gd)<br>tide_crab|常规与变体|提示　一群横着走的小蟹；退潮时翻着肚子搁浅在沙洲上，一下就死<br>数值　生命系数 0.5、速度 3.25、警戒 8、攻击比例 0.03、间隔 0.9<br>区域表引用　渔市、礁石滩、盐场、海床老城、沉船墓地<br>行为脚本　swarm.gd|
|[随潮者](../game/actors/monsters/ai/charger.gd)<br>tide_drowned|常规与变体|提示　淹死的人，跟着潮水冲进来；红线亮起就要扑过来，往旁边躲<br>数值　生命系数 0.9、速度 3、警戒 8、攻击比例 0.05<br>区域表引用　献祭长堤、渔市、灯塔 塔脚礁石、灯塔 塔身、灯塔 灯室、下城水巷、城主府 一楼、城主府 二楼、城主府 三楼、海床老城、沉船墓地、潮钟楼<br>行为脚本　charger.gd|
|[潮主奥德温](../game/actors/monsters/bosses/tide_lord.gd)<br>tide_lord|首领|数值　生命系数 32、速度 1.3、警戒 12、攻击比例 0.12、间隔 1.8<br>区域表引用　潮汐祭台<br>行为脚本　tide_lord.gd|
|[獠牙](../game/actors/monsters/bosses/tusk.gd)<br>tusk|首领|数值　生命系数 20、速度 3、警戒 8、攻击比例 0.07、间隔 1.6<br>区域表引用　獠牙巢穴<br>行为脚本　tusk.gd|
|[亡灵祭司](../game/actors/monsters/ai/reviver.gd)<br>undead_priest|常规与变体|提示　念咒复活骷髅，打它能打断念咒<br>数值　生命系数 0.9、速度 1.75、警戒 8、攻击比例 0.06、间隔 2.5<br>区域表引用　墓地<br>行为脚本　reviver.gd|
|[吸血蝙蝠](../game/actors/monsters/ai/skirmisher.gd)<br>vampire_bat|常规与变体|提示　咬人会回血，盯着一只打<br>数值　生命系数 0.5、速度 4.5、警戒 8、攻击比例 0.025<br>区域表引用　蝙蝠深坑 第 1 层、蝙蝠深坑 第 2 层、地下墓穴 第 3 层<br>行为脚本　skirmisher.gd|
|[向导瓦西里](../game/actors/monsters/bosses/vasily.gd)<br>vasily|首领|数值　生命系数 34、速度 1.6、警戒 12、攻击比例 0.12、间隔 2<br>区域表引用　避风屋<br>行为脚本　vasily.gd|
|[哭丧妇](../game/actors/monsters/elites/wailer.gd)<br>wailer|精英|提示　哭声里淹死的人站起来、身边的怪不怕打；先打她，打她能打断<br>数值　生命系数 4.5、速度 1.75、警戒 8、攻击比例 0.08、间隔 2.4<br>区域表引用　献祭长堤、渔市、城主府 二楼<br>行为脚本　wailer.gd|
|[水怪](../game/actors/monsters/act7/water_fiend.gd)<br>water_fiend|第七幕|数值　生命系数 8、速度 2.2、警戒 100、攻击比例 0.05、间隔 1.6<br>行为脚本　water_fiend.gd|
|[水魔王](../game/actors/monsters/act7/water_lord.gd)<br>water_lord|第七幕|数值　生命系数 30、速度 1.4、警戒 100、攻击比例 0.1、间隔 2.2<br>区域表引用　浅水滩<br>行为脚本　water_lord.gd|
|[低语祭司](../game/actors/monsters/ai/reviver.gd)<br>whisper_priest|精英|提示　能把死掉的精英拉起来，优先击杀，打它能打断<br>数值　生命系数 4.5、速度 1.75、警戒 8、攻击比例 0.09、间隔 2.2<br>区域表引用　门之回响、门前、古战场、守门人的墓<br>行为脚本　reviver.gd|
|[低语者](../game/actors/monsters/ai/caster.gd)<br>whisperer|常规与变体|提示　放电球、在你脚下放电圈，贴近了会闪走<br>数值　生命系数 1、速度 1.75、警戒 8、攻击比例 0.08、间隔 2<br>区域表引用　门前、低语回廊<br>行为脚本　caster.gd|
|[白喉](../game/actors/monsters/bosses/whitethroat.gd)<br>whitethroat|首领|数值　生命系数 20、速度 3.6、警戒 9<br>区域表引用　狼道<br>行为脚本　whitethroat.gd|
|[狂信徒](../game/actors/monsters/ai/swarm.gd)<br>zealot|常规与变体|提示　不要命地冲上来，人多时用旋风斩<br>数值　生命系数 0.6、速度 3.25、警戒 8、攻击比例 0.035、间隔 0.8<br>区域表引用　废弃钟楼 第 1 层、废弃钟楼 第 2 层、废弃钟楼 第 3 层、修道院外庭、血之回响、修道院 第 1 层、修道院 第 2 层<br>行为脚本　swarm.gd|
|[僵尸](../game/actors/monsters/ai/melee.gd)<br>zombie|常规与变体|提示　又慢又耐打，别被一群围住<br>数值　生命系数 2.5、速度 1.25、警戒 6、攻击比例 0.05、间隔 1.4<br>区域表引用　枯骨丘陵、地下墓穴 第 1 层、地下墓穴 第 2 层、地下墓穴 第 3 层、修道院外庭、灰雾沼泽、墓地、沉没礼拜堂<br>行为脚本　melee.gd|

## 佣兵

|名称 / ID|分类|规则与参数|
|---|---|---|
|[弓手](../game/actors/allies/merc_defs.gd)<br>archer|远程|职责　站在后面点射<br>武器　bow<br>属性　life 1.35 · dmg 0.5 · armor 0.9 · 格挡率 0<br>连射　对一个敌人连射 3 箭<br>钉射　一箭让目标减速<br>后跳　被贴身时往后跳开|
|[盾卫](../game/actors/allies/merc_defs.gd)<br>guard|近战|职责　挡在前面，把怪拉住<br>武器　sword、axe、mace<br>属性　life 2.1 · dmg 0.6 · armor 1.3 · 格挡率 25<br>盾击　把面前的一个敌人打晕 1 秒<br>挑衅　大喊一声，身边的普通敌人 3 秒内只打它<br>盾墙　（被动）格挡率高，被围住时更高|
|[术士](../game/actors/allies/merc_defs.gd)<br>mage|施法|职责　站在后面放火球、冻住近身的<br>武器　staff<br>属性　life 1.1 · dmg 0.55 · armor 0.8 · 格挡率 0<br>火球　打中炸开一小圈<br>冰霜新星　身边一圈敌人减速<br>闪现　被贴身时闪到远处|

## 深渊之力

|名称 / ID|分类|规则与参数|
|---|---|---|
|[狂战之力](../data/abyss.txt)<br>ancient_berserker|古代狂战士|每点　攻击速度 0.005 · 暴击伤害 0.03 · 战吼时间 0.02<br>100 点　攻击速度 0.5 · 暴击伤害 3 · 战吼时间 2|
|[暗黑之力](../data/abyss.txt)<br>dark_god|暗黑之神|每点　增强伤害 0.03 · 法术增强 0.03 · 召唤物伤害 0.03<br>100 点　增强伤害 3 · 法术增强 3 · 召唤物伤害 3|
|[邪术之力](../data/abyss.txt)<br>evil_warlock|邪恶术士|每点　施法速度 0.005 · 诅咒范围 0.02 · 诅咒时间 0.02<br>100 点　施法速度 0.5 · 诅咒范围 2 · 诅咒时间 2|
|[王者之力](../data/abyss.txt)<br>fallen_king|堕落的国王保罗|每点　生命偷取 0.002 · 全抗性 0.005 · 寻宝 0.05<br>100 点　生命偷取 0.2 · 全抗性 0.5 · 寻宝 5|
|[火焰之力](../data/abyss.txt)<br>fire_demon|火焰恶魔|每点　燃烧伤害 0.03 · 范围伤害 0.03 · 火焰抗性 0.01<br>100 点　燃烧伤害 3 · 范围伤害 3 · 火焰抗性 1|
|[寒冰之力](../data/abyss.txt)<br>ice_demon|冰魔|每点　冻住几率 0.005 · 投射伤害 0.03 · 冰冷抗性 0.01<br>100 点　冻住几率 0.5 · 投射伤害 3 · 冰冷抗性 1|
|[瘟疫之力](../data/abyss.txt)<br>plague_mage|瘟疫法师|每点　持续伤害 0.03 · 毒素抗性 0.01 · 召唤物吸血 0.002<br>100 点　持续伤害 3 · 毒素抗性 1 · 召唤物吸血 0.2|
|[潮汐之力](../data/abyss.txt)<br>tide_lord|潮主奥德温|每点　life_pct 0.02 · 召唤物生命 0.03 · 法力回复 0.02<br>100 点　life_pct 2 · 召唤物生命 3 · 法力回复 2|
|[风雪之力](../data/abyss.txt)<br>vasily|向导瓦西里|每点　移动速度 0.005 · 增强防御 0.03 · 冷却缩减 0.003<br>100 点　移动速度 0.5 · 增强防御 3 · 冷却缩减 0.3|
|[流水之力](../data/abyss.txt)<br>water_lord|水魔王|每点　技能消耗减免 0.005 · 持续时间 0.02 · 格挡率 0.005<br>100 点　技能消耗减免 0.5 · 持续时间 2 · 格挡率 0.5|

## 回响之门

|名称 / ID|分类|规则与参数|
|---|---|---|
|[血之回响](../game/world/echo_gate.gd)<br>blood|血之女王|入口　血之回响<br>合成　血钥碎片 ×3 + 传奇精华 ×1<br>钥匙　血之钥<br>心　血之回响之心|
|[骨之回响](../game/world/echo_gate.gd)<br>bone|骸骨君王|入口　骨之回响<br>合成　骨钥碎片 ×3 + 传奇精华 ×1<br>钥匙　骨之钥<br>心　骨之回响之心|
|[炉之回响](../game/world/echo_gate.gd)<br>fire|熔炉之主|入口　炉之回响<br>合成　炉钥碎片 ×3 + 传奇精华 ×1<br>钥匙　炉之钥<br>心　炉之回响之心|
|[门之回响](../game/world/echo_gate.gd)<br>gate|千面|入口　门之回响<br>合成　门钥碎片 ×3 + 传奇精华 ×1<br>钥匙　门之钥<br>心　门之回响之心|
|[门后](../game/world/echo_gate.gd)<br>beyond|暗黑之神|入口　门后<br>合成　四种回响之心各一枚<br>钥匙　门后之钥|

## 系统设置

|名称 / ID|分类|规则与参数|
|---|---|---|
|[总音量](../game/ui/screens/settings_screen.gd)<br>master_volume|声音|默认　100%<br>范围或选项　0、100|
|[音乐](../game/ui/screens/settings_screen.gd)<br>music_volume|声音|默认　70%<br>范围或选项　0、100|
|[音效](../game/ui/screens/settings_screen.gd)<br>sfx_volume|声音|默认　100%<br>范围或选项　0、100|
|[自动拾取装备](../game/ui/screens/settings_screen.gd)<br>auto_pickup|拾取与过滤|默认　开<br>范围或选项　开、关|
|[捡到的装备自动上锁](../game/ui/screens/settings_screen.gd)<br>pickup_lock|拾取与过滤|默认　关<br>范围或选项　开、关|
|[拾取规则](../game/ui/screens/settings_screen.gd)<br>pickup_rule|拾取与过滤|默认　关<br>范围或选项　开、关|
|[规则：品质](../game/ui/screens/settings_screen.gd)<br>pickup_quality|拾取与过滤|默认　白装起<br>范围或选项　白装起、绿装起、蓝装起、只要套装、暗金|
|[规则：物品等级](../game/ui/screens/settings_screen.gd)<br>pickup_level|拾取与过滤|默认　不限<br>范围或选项　不限、低 10 级内、低 5 级内、不低于我|
|[显示白装](../game/ui/screens/settings_screen.gd)<br>show_white|拾取与过滤|默认　开<br>范围或选项　开、关|
|[显示绿装](../game/ui/screens/settings_screen.gd)<br>show_blue|拾取与过滤|默认　开<br>范围或选项　开、关|
|[显示带孔白装](../game/ui/screens/settings_screen.gd)<br>show_socketed|拾取与过滤|默认　开<br>范围或选项　开、关|
|[显示蓝装、套装、暗金](../game/ui/screens/settings_screen.gd)<br>show_rare|拾取与过滤|范围或选项　始终显示|
|[按键大小](../game/ui/screens/settings_screen.gd)<br>button_scale|操作|默认　100%<br>范围或选项　80、110|
|[按键透明度](../game/ui/screens/settings_screen.gd)<br>button_alpha|操作|默认　80%<br>范围或选项　30、100|
|[摇杆方式](../game/ui/screens/settings_screen.gd)<br>joystick_follow|操作|默认　固定<br>范围或选项　固定、动态|
|[攻击范围提示](../game/ui/screens/settings_screen.gd)<br>attack_preview|操作|默认　关<br>范围或选项　开、关|
|[左手模式](../game/ui/screens/settings_screen.gd)<br>left_hand|操作|默认　关<br>范围或选项　开、关|
|[自定义按键位置](../game/ui/screens/settings_screen.gd)<br>edit_layout|操作|范围或选项　按钮|
|[自动锁定优先级](../game/ui/screens/settings_screen.gd)<br>target_priority|操作|默认　最近的敌人<br>范围或选项　最近的敌人、精英优先|
|[触感震动](../game/ui/screens/settings_screen.gd)<br>vibration|操作|默认　开<br>范围或选项　开、关|
|[跳过已读对话](../game/ui/screens/settings_screen.gd)<br>skip_read|游戏|默认　开<br>范围或选项　开、关|
|[回城自动补满药水](../game/ui/screens/settings_screen.gd)<br>auto_potions|游戏|默认　开<br>范围或选项　开、关|
|[怪物数量](../game/ui/screens/settings_screen.gd)<br>monster_count|游戏|默认　高<br>范围或选项　低、中、高|
|[新手提示](../game/ui/screens/settings_screen.gd)<br>tips|游戏|默认　开<br>范围或选项　开、关|
|[重置所有提示](../game/ui/screens/settings_screen.gd)<br>reset_tips|游戏|范围或选项　按钮|
|[语言](../game/ui/screens/settings_screen.gd)<br>language|游戏|范围或选项　简体中文|
|[帧率上限](../game/ui/screens/settings_screen.gd)<br>fps|画面|默认　60<br>范围或选项　30、60|
|[粒子效果](../game/ui/screens/settings_screen.gd)<br>particles|画面|默认　高<br>范围或选项　低、高|
|[屏幕震动](../game/ui/screens/settings_screen.gd)<br>shake|画面|默认　开<br>范围或选项　关、弱、开|
|[屏幕闪光](../game/ui/screens/settings_screen.gd)<br>screen_flash|画面|默认　开<br>范围或选项　开、关|
|[光照效果](../game/ui/screens/settings_screen.gd)<br>lighting|画面|默认　开<br>范围或选项　开、关|
|[画面亮度](../game/ui/screens/settings_screen.gd)<br>brightness|画面|默认　76%<br>范围或选项　40、100|
|[伤害数字](../game/ui/screens/settings_screen.gd)<br>damage_numbers|画面|默认　全部<br>范围或选项　全部、只显示暴击、关闭|
|[游戏时屏幕常亮](../game/ui/screens/settings_screen.gd)<br>keep_awake|画面|默认　开<br>范围或选项　开、关|

## 神龛

|名称 / ID|分类|规则与参数|
|---|---|---|
|[力量神龛](../game/world/shrine.gd)<br>damage|120 秒|效果　伤害 +30%|
|[经验神龛](../game/world/shrine.gd)<br>exp|120 秒|效果　获得的经验 +50%|
|[寻宝神龛](../game/world/shrine.gd)<br>mf|120 秒|效果　寻宝 +100%|
|[迅捷神龛](../game/world/shrine.gd)<br>speed|120 秒|效果　移动速度 +30%|

## 怪物词缀

|名称 / ID|分类|规则与参数|
|---|---|---|
|[狂暴](../game/actors/monsters/monster_affixes.gd)<br>berserk|精英与冠军|标识　berserk<br>处理　抽取与静态加成见 MonsterAffixes，战斗中触发见 Monster。|
|[冰冷光环](../game/actors/monsters/monster_affixes.gd)<br>cold|精英与冠军|标识　cold<br>处理　抽取与静态加成见 MonsterAffixes，战斗中触发见 Monster。|
|[火焰强化](../game/actors/monsters/monster_affixes.gd)<br>fire|精英与冠军|标识　fire<br>处理　抽取与静态加成见 MonsterAffixes，战斗中触发见 Monster。|
|[吸血](../game/actors/monsters/monster_affixes.gd)<br>leech|精英与冠军|标识　leech<br>处理　抽取与静态加成见 MonsterAffixes，战斗中触发见 Monster。|
|[闪电强化](../game/actors/monsters/monster_affixes.gd)<br>lightning|精英与冠军|标识　lightning<br>处理　抽取与静态加成见 MonsterAffixes，战斗中触发见 Monster。|
|[多重射击](../game/actors/monsters/monster_affixes.gd)<br>multishot|精英与冠军|标识　multishot<br>处理　抽取与静态加成见 MonsterAffixes，战斗中触发见 Monster。|
|[迅捷](../game/actors/monsters/monster_affixes.gd)<br>swift|精英与冠军|标识　swift<br>处理　抽取与静态加成见 MonsterAffixes，战斗中触发见 Monster。|
|[传送](../game/actors/monsters/monster_affixes.gd)<br>teleport|精英与冠军|标识　teleport<br>处理　抽取与静态加成见 MonsterAffixes，战斗中触发见 Monster。|
|[坚韧](../game/actors/monsters/monster_affixes.gd)<br>tough|精英与冠军|标识　tough<br>处理　抽取与静态加成见 MonsterAffixes，战斗中触发见 Monster。|

## 武器动作

|名称 / ID|分类|规则与参数|
|---|---|---|
|[剑 + 盾](../game/items/weapon_defs.gd)<br>sword|武器原型|基础间隔　0.5 秒<br>距离　34 px<br>说明　物品生效后由 Player.apply_stats 覆盖伤害与暴击，间隔另受攻速影响。|
|[斧 + 盾](../game/items/weapon_defs.gd)<br>axe|武器原型|基础间隔　0.58 秒<br>距离　34 px<br>说明　物品生效后由 Player.apply_stats 覆盖伤害与暴击，间隔另受攻速影响。|
|[锤 + 盾](../game/items/weapon_defs.gd)<br>mace|武器原型|基础间隔　0.7 秒<br>距离　32 px<br>说明　物品生效后由 Player.apply_stats 覆盖伤害与暴击，间隔另受攻速影响。|
|[巨剑](../game/items/weapon_defs.gd)<br>greatsword|武器原型|基础间隔　0.68 秒<br>距离　44 px<br>说明　物品生效后由 Player.apply_stats 覆盖伤害与暴击，间隔另受攻速影响。|
|[巨斧](../game/items/weapon_defs.gd)<br>greataxe|武器原型|基础间隔　0.78 秒<br>距离　42 px<br>说明　物品生效后由 Player.apply_stats 覆盖伤害与暴击，间隔另受攻速影响。|
|[巨锤](../game/items/weapon_defs.gd)<br>maul|武器原型|基础间隔　0.9 秒<br>距离　40 px<br>说明　物品生效后由 Player.apply_stats 覆盖伤害与暴击，间隔另受攻速影响。|
|[法杖](../game/items/weapon_defs.gd)<br>staff|武器原型|基础间隔　0.8 秒<br>距离　38 px<br>说明　物品生效后由 Player.apply_stats 覆盖伤害与暴击，间隔另受攻速影响。|
|[魔杖](../game/items/weapon_defs.gd)<br>wand|武器原型|基础间隔　0.55 秒<br>距离　28 px<br>说明　物品生效后由 Player.apply_stats 覆盖伤害与暴击，间隔另受攻速影响。|

## 赌博

|名称 / ID|分类|规则与参数|
|---|---|---|
|[武器](../game/ui/screens/gamble_screen.gd)<br>weapon|部位价格|价格单位　10<br>抽取　gamble 品质表，最低魔法，MF 为 0|
|[副手](../game/ui/screens/gamble_screen.gd)<br>offhand|部位价格|价格单位　9<br>抽取　gamble 品质表，最低魔法，MF 为 0|
|[头盔](../game/ui/screens/gamble_screen.gd)<br>helm|部位价格|价格单位　8<br>抽取　gamble 品质表，最低魔法，MF 为 0|
|[衣服](../game/ui/screens/gamble_screen.gd)<br>armor|部位价格|价格单位　9.5<br>抽取　gamble 品质表，最低魔法，MF 为 0|
|[手套](../game/ui/screens/gamble_screen.gd)<br>gloves|部位价格|价格单位　7<br>抽取　gamble 品质表，最低魔法，MF 为 0|
|[腰带](../game/ui/screens/gamble_screen.gd)<br>belt|部位价格|价格单位　7<br>抽取　gamble 品质表，最低魔法，MF 为 0|
|[鞋子](../game/ui/screens/gamble_screen.gd)<br>boots|部位价格|价格单位　7<br>抽取　gamble 品质表，最低魔法，MF 为 0|
|[项链](../game/ui/screens/gamble_screen.gd)<br>amulet|部位价格|价格单位　13<br>抽取　gamble 品质表，最低魔法，MF 为 0|
|[戒指](../game/ui/screens/gamble_screen.gd)<br>ring|部位价格|价格单位　12<br>抽取　gamble 品质表，最低魔法，MF 为 0|

## 等级成长

|等级|基础生命|参考一击|怪物基准生命|白武均伤|参考法伤|同级普怪经验|升级经验|金币单位|雇佣费|复活费|
|---|---|---|---|---|---|---|---|---|---|---|
|1|100|8|9.6|5.632|4.09344|5|60|5.5|110|28|
|2|110|8.4|10.08|5.9136|4.29811|7|99|5.775|116|29|
|3|120|8.82|10.584|6.20928|4.51302|8|148|6.06375|121|30|
|4|130|9.261|11.1132|6.51974|4.73867|10|207|6.36694|127|32|
|5|140|9.72405|11.66886|6.84573|4.9756|11|275|6.68528|134|33|
|6|150|10.21025|12.2523|7.18802|5.22438|13|391|7.01955|140|35|
|7|160|10.72077|12.86492|7.54742|5.4856|14|525|7.37053|147|37|
|8|170|11.2568|13.50816|7.92479|5.75988|16|678|7.73905|155|39|
|9|180|11.81964|14.18357|8.32103|6.04788|17|850|8.126|163|41|
|10|190|12.41063|14.89275|8.73708|6.35027|19|1542|8.53231|171|43|
|11|200|13.03116|15.63739|9.17393|6.66778|20|2333|8.95892|179|45|
|12|210|13.68271|16.41926|9.63263|7.00117|22|3225|9.40687|188|47|
|13|220|14.36685|17.24022|10.11426|7.35123|23|4140|9.87721|198|49|
|14|230|15.08519|18.10223|10.61998|7.71879|25|5145|10.37107|207|52|
|15|240|15.83945|19.00734|9.96302|7.2413|26|6240|10.88962|218|54|
|16|250|16.63143|19.95771|10.46117|7.60337|28|6875|11.4341|229|57|
|17|260|17.463|20.9556|10.98422|7.98353|29|7540|12.00581|240|60|
|18|270|18.33615|22.00338|11.53344|8.38271|31|8235|12.6061|252|63|
|19|280|19.25295|23.10354|12.11011|8.80185|32|8720|13.23641|265|66|
|20|290|20.2156|24.25872|12.71561|9.24194|34|9213|13.89823|278|69|
|21|300|21.22638|25.47166|13.35139|9.70404|35|9713|14.59314|292|73|
|22|310|22.2877|26.74524|14.01896|10.18924|37|10220|15.32279|306|77|
|23|320|23.40209|28.0825|14.71991|10.6987|38|10830|16.08893|322|80|
|24|330|24.57219|29.48663|15.45591|11.23363|40|11455|16.89338|338|84|
|25|340|25.8008|30.96096|16.2287|11.79532|41|12095|17.73805|355|89|
|26|350|27.09084|32.50901|17.04014|12.38508|43|12750|18.62495|372|93|
|27|360|28.44538|34.13446|17.89214|13.00434|44|13640|19.5562|391|98|
|28|370|29.86765|35.84118|18.78675|13.65455|46|14560|20.53401|411|103|
|29|380|31.36103|37.63324|19.72609|14.33728|47|15510|21.56071|431|108|
|30|390|32.92908|39.5149|18.70372|13.5942|49|16490|22.63875|453|113|
|31|400|34.57554|41.49065|19.63891|14.27391|50|17300|23.77068|475|119|
|32|410|36.30432|43.56518|20.62085|14.98761|52|18128|24.95922|499|125|
|33|420|38.11953|45.74344|21.65189|15.73699|53|18974|26.20718|524|131|
|34|430|40.02551|48.03061|22.73449|16.52384|55|19838|27.51754|550|138|
|35|440|42.02678|50.43214|20.5511|14.93691|56|20720|28.89341|578|144|
|36|450|44.12812|52.95375|21.57865|15.68376|58|21620|30.33808|607|152|
|37|460|46.33453|55.60143|22.65758|16.46794|59|22538|31.85499|637|159|
|38|470|48.65126|58.38151|23.79046|17.29134|61|23474|33.44774|669|167|
|39|480|51.08382|61.30058|24.97999|18.15591|62|24428|35.12013|702|176|
|40|490|53.63801|64.36561|26.22899|19.0637|64|25400|36.87613|738|184|
|41|500|56.31991|67.58389|27.54044|20.01689|65|27625|38.71994|774|194|
|42|510|59.13591|70.96309|28.91746|21.01773|67|29925|40.65593|813|203|
|43|520|62.0927|74.51124|30.36333|22.06862|68|32300|42.68873|854|213|
|44|530|65.19734|78.2368|31.8815|23.17205|70|34750|44.82317|896|224|
|45|540|68.4572|82.14864|30.80574|22.39017|71|37275|47.06433|941|235|
|46|550|71.88006|86.25607|32.34603|23.50968|73|39875|49.41754|988|247|
|47|560|75.47407|90.56888|33.96333|24.68517|74|42550|51.88842|1038|259|
|48|570|79.24777|95.09732|35.6615|25.91942|76|45300|54.48284|1090|272|
|49|580|83.21016|99.85219|37.44457|27.21539|77|48125|57.20698|1144|286|
|50|590|87.37067|104.8448|33.89982|24.639|79|51025|60.06733|1201|300|
|51|600|91.7392|110.08704|35.59481|25.87095|80|54400|63.0707|1261|315|
|52|610|96.32616|115.59139|37.37455|27.1645|82|57865|66.22423|1324|331|
|53|620|101.14247|121.37096|39.24328|28.52273|83|61420|69.53545|1391|348|
|54|630|106.19959|127.43951|41.20544|29.94886|85|65065|73.01222|1460|365|
|55|640|111.50957|133.81148|43.26571|31.44631|86|68800|76.66283|1533|383|
|56|650|117.08505|140.50206|45.429|33.01862|88|72625|80.49597|1610|402|
|57|660|122.9393|147.52716|47.70045|34.66955|89|76540|84.52077|1690|423|
|58|670|129.08626|154.90352|50.08547|36.40303|91|80545|88.74681|1775|444|
|59|680|135.54058|162.64869|52.58974|38.22318|92|84640|93.18415|1864|466|
|60|690|142.31761|170.78113|55.21923|40.13434|94|88825|97.84335|1957|489|
|61|700|149.43349|179.32018|57.98019|42.14106|95|93944|102.73552|2055|514|
|62|710|156.90516|188.28619|52.56323|38.20391|97|99181|107.8723|2157|539|
|63|720|164.75042|197.7005|55.19139|40.11411|98|104533|113.26591|2265|566|
|64|730|172.98794|207.58553|57.95096|42.11981|100|110003|118.92921|2379|595|
|65|740|181.63734|217.96481|60.84851|44.2258|101|115589|124.87567|2498|624|
|66|750|190.7192|228.86305|63.89093|46.43709|103|121292|131.11945|2622|656|
|67|760|200.25516|240.3062|67.08548|48.75895|104|127111|137.67543|2754|688|
|68|770|210.26792|252.32151|70.43975|51.19689|106|133047|144.5592|2891|723|
|69|780|220.78132|264.93758|73.96174|53.75674|107|139100|151.78716|3036|759|
|70|790|231.82039|278.18446|77.65983|56.44458|109|0|159.37651|3188|797|

## 深渊曲线

|层数|怪物等级|生命倍率|伤害倍率|掉落步数|精英词缀|冠军词缀|
|---|---|---|---|---|---|---|
|0|45|1|1|3|2|1|
|1|47|1|1|4|2|1|
|2|48|1|1|5|2|1|
|3|50|1|1|6|2|1|
|4|52|1|1|7|2|1|
|5|53|1|1|8|2|1|
|6|55|1|1|9|3|1|
|7|57|1|1|10|3|1|
|8|58|1|1|11|3|1|
|9|60|1|1|12|3|1|
|10|62|1|1|13|3|1|
|11|63|1|1|14|3|1|
|12|65|1|1|15|3|2|
|13|67|1|1|15|3|2|
|14|68|1|1|15|3|2|
|15|70|1|1|15|3|2|
|16|70|1.09|1.14|15|3|2|
|17|70|1.1881|1.2996|15|3|2|
|18|70|1.29503|1.48154|15|3|2|
|19|70|1.41158|1.68896|15|3|2|
|20|70|1.53862|1.92541|15|3|2|
|21|70|1.64633|2.13721|15|3|2|
|22|70|1.76157|2.3723|15|3|2|
|23|70|1.88488|2.63326|15|3|2|
|24|70|2.01682|2.92291|15|3|2|
|25|70|2.158|3.24444|15|3|2|
|26|70|2.2659|3.53643|15|3|2|
|27|70|2.37919|3.85471|15|3|2|
|28|70|2.49815|4.20164|15|3|2|
|29|70|2.62306|4.57979|15|3|2|
|30|70|2.75422|4.99197|15|3|2|
|31|70|2.86438|5.3414|15|3|2|
|32|70|2.97896|5.7153|15|3|2|
|33|70|3.09812|6.11537|15|3|2|
|34|70|3.22204|6.54345|15|3|2|
|35|70|3.35092|7.00149|15|3|2|
|36|70|3.48496|7.4916|15|3|2|
|37|70|3.62436|8.01601|15|3|2|
|38|70|3.76933|8.57713|15|3|2|
|39|70|3.92011|9.17753|15|3|2|
|40|70|4.07691|9.81995|15|3|2|
|41|70|4.19922|10.40915|15|3|2|
|42|70|4.3252|11.0337|15|3|2|
|43|70|4.45495|11.69572|15|3|2|
|44|70|4.5886|12.39746|15|3|2|
|45|70|4.72626|13.14131|15|3|2|
|46|70|4.86805|13.92979|15|3|2|
|47|70|5.01409|14.76558|15|3|2|
|48|70|5.16451|15.65151|15|3|2|
|49|70|5.31944|16.5906|15|3|2|
|50|70|5.47903|17.58604|15|3|2|
|51|70|5.6434|18.6412|15|3|2|
|52|70|5.8127|19.75968|15|3|2|
|53|70|5.98708|20.94526|15|3|2|
|54|70|6.16669|22.20197|15|3|2|
|55|70|6.3517|23.53409|15|3|2|
|56|70|6.54225|24.94613|15|3|2|
|57|70|6.73851|26.4429|15|3|2|
|58|70|6.94067|28.02948|15|3|2|
|59|70|7.14889|29.71125|15|3|2|
|60|70|7.36336|31.49392|15|3|2|
|61|70|7.58426|33.38356|15|3|2|
|62|70|7.81178|35.38657|15|3|2|
|63|70|8.04614|37.50976|15|3|2|
|64|70|8.28752|39.76035|15|3|2|
|65|70|8.53615|42.14597|15|3|2|
|66|70|8.79223|44.67473|15|3|2|
|67|70|9.056|47.35521|15|3|2|
|68|70|9.32768|50.19652|15|3|2|
|69|70|9.60751|53.20832|15|3|2|
|70|70|9.89573|56.40081|15|3|2|
|71|70|10.19261|59.78486|15|3|2|
|72|70|10.49838|63.37196|15|3|2|
|73|70|10.81334|67.17427|15|3|2|
|74|70|11.13774|71.20473|15|3|2|
|75|70|11.47187|75.47701|15|3|2|
|76|70|11.81602|80.00563|15|3|2|
|77|70|12.1705|84.80597|15|3|2|
|78|70|12.53562|89.89433|15|3|2|
|79|70|12.91169|95.28799|15|3|2|
|80|70|13.29904|101.00527|15|3|2|
|81|70|13.69801|107.06558|15|3|2|
|82|70|14.10895|113.48952|15|3|2|
|83|70|14.53222|120.29889|15|3|2|
|84|70|14.96819|127.51682|15|3|2|
|85|70|15.41723|135.16783|15|3|2|
|86|70|15.87975|143.2779|15|3|2|
|87|70|16.35614|151.87458|15|3|2|
|88|70|16.84682|160.98705|15|3|2|
|89|70|17.35223|170.64628|15|3|2|
|90|70|17.8728|180.88505|15|3|2|
|91|70|18.40898|191.73816|15|3|2|
|92|70|18.96125|203.24245|15|3|2|
|93|70|19.53009|215.43699|15|3|2|
|94|70|20.11599|228.36321|15|3|2|
|95|70|20.71947|242.065|15|3|2|
|96|70|21.34105|256.5889|15|3|2|
|97|70|21.98128|271.98424|15|3|2|
|98|70|22.64072|288.30329|15|3|2|
|99|70|23.31995|305.60149|15|3|2|
|100|70|24.01954|323.93758|15|3|2|
