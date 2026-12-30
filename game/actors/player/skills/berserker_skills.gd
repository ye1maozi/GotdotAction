class_name BerserkerSkills


const PAGES := ["战技", "战吼", "本能"]
const ATTACK := "attack"

const OLD_IDS := ["bash", "leap", "warcry", "slam", "whirlwind"]

const SANDBOX_SLOTS := ["attack", "bash", "leap", "warcry", "slam", "whirlwind"]

const PAGE_IDS := [
	["attack", "bash", "frenzy", "chain_axe", "leap", "execute", "slam", "whirlwind", "fury"],
	["howl", "warcry", "war_shout", "scavenge"],
	["m_sword", "m_axe", "m_mace", "pain_rage", "blood_rage", "unbroken", "iron_bone"],
]

const LIST := {

	"attack": {"name": "攻击", "short": "攻", "page": 0, "basic": true,
		"cost": "没有冷却 · 命中获得怒气",
		"desc": "向前挥砍，面前扇形里的敌人都会被打到，按住一直砍。基础技能，一直会，不用加点。"},
	"bash": {"name": "架势重击", "short": "架", "page": 0, "aim": "hold",
		"cost": "冷却 3 秒 · 命中获得怒气",
		"desc": "点一下：把面前的一个敌人打飞，撞到墙会晕；撞到别的敌人，两个都受伤、都晕，被撞的还会接着往前滑。按住：站定举起架势，正面受到的伤害减少 70%，最多 3 秒；松手打飞面前的敌人，挡下的伤害越多、护甲越高，这一下越重。拖动技能键选方向。精英和 Boss 打不飞。",
		"grow": [["伤害", "dmg", "%d%% 武器伤害"], ["晕眩", "stun", "%.2f 秒"], ["挡下伤害", "store", "每挡 1%% 生命 +%.1f%%"]],

		"vals": {"dmg": [200.0, 8.8], "stun": [1.0, 0.05], "cd": [3.0, 0.0], "rage": [15.0, 0.0],
			"guard": [70.0, 0.0], "hold": [3.0, 0.0], "store": [8.0, 0.2], "armor": [200.0, 0.0], "cap": [600.0, 0.0]}},
	"frenzy": {"name": "狂乱", "short": "狂", "page": 0,
		"cost": "没有冷却 · 命中获得怒气",
		"desc": "往前一步连砍，按住一直砍。每次砍中叠一层狂乱（最多 5 层），每层加快攻击和移动；3 秒没砍中就掉光。",
		"grow": [["伤害", "dmg", "%d%% 武器伤害"], ["每层攻速", "spd", "+%.1f%%"], ["每层移速", "move", "+%.1f%%"]],
		"vals": {"dmg": [68.0, 2.992], "spd": [3.0, 0.15], "move": [4.0, 0.3], "rage": [6.0, 0.0]}},
	"chain_axe": {"name": "链斧", "short": "链", "page": 0, "aim": "direction",
		"cost": "命中获得怒气",
		"desc": "甩出带铁链的斧头，勾住路上第一个敌人：普通敌人被拖到你脚下，晕一下；精英和 Boss 拖不动，就把你自己拽过去。拖动技能键选方向，点一下朝最近的敌人。",
		"grow": [["伤害", "dmg", "%d%% 武器伤害"], ["距离", "range", "%.1f 格"], ["冷却", "cd", "%.1f 秒"]],
		"vals": {"dmg": [100.0, 4.4], "range": [6.0, 0.1], "cd": [5.0, -0.1, 3.0], "rage": [10.0, 0.0], "stun": [0.5, 0.0]}},
	"leap": {"name": "跳斩", "short": "跳", "page": 0, "aim": "point",
		"cost": "",
		"desc": "跳向落点砸地，落地时伤害周围的敌人，把普通敌人震倒一下。跳在空中时不会受伤。拖动技能键选落点，点一下跳向最近的敌人。",
		"grow": [["落地伤害", "dmg", "%d%% 武器伤害"], ["冷却", "cd", "%.1f 秒"]],
		"vals": {"dmg": [100.0, 4.4], "cd": [6.0, -0.1, 4.0], "stun": [0.4, 0.0]}},
	"execute": {"name": "处决", "short": "决", "page": 0,
		"cost": "冷却 2 秒",
		"desc": "砍一刀。对晕眩或残血的敌人伤害翻几倍，对别的敌人只是普通的一刀；砍死目标时冷却立刻好，并获得怒气。会自动挑身边晕眩或残血的敌人。",
		"grow": [["伤害", "dmg", "%d%% 武器伤害"], ["晕眩或残血时", "mult", "× %.2f"], ["残血", "low", "生命低于 %.1f%%"]],
		"vals": {"dmg": [115.0, 5.06], "mult": [3.0, 0.0], "low": [25.0, 0.25, 30.0], "cd": [2.0, 0.0], "rage": [15.0, 0.0]}},
	"slam": {"name": "地裂", "short": "裂", "page": 0,
		"cost": "15 怒气 · 冷却 2 秒",
		"desc": "砸地，把身边一圈的敌人吸到脚下，受伤并减速 2 秒。精英和 Boss 吸不动，但照样受伤。",
		"grow": [["伤害", "dmg", "%d%% 武器伤害"], ["范围", "radius", "%.2f 格"], ["减速", "slow", "%d%%"]],
		"vals": {"dmg": [200.0, 8.8], "radius": [3.5, 0.05], "slow": [30.0, 1.0, 50.0], "cd": [2.0, 0.0], "cost": [15.0, 0.0]}},
	"whirlwind": {"name": "旋风斩", "short": "旋", "page": 0, "aim": "hold",
		"cost": "每秒 20 怒气",
		"desc": "按住一直转，用摇杆控制方向，可以穿过敌人。身上的怒气越多转得越疼：没有怒气时每一下 85%，每有 1 点怒气多 0.3%（100 怒气 115%，200 怒气 145%）。转的时候，装备的命中回怒每转一圈（4 下）算一次。",
		"grow": [["每一下", "dmg", "%d%% 武器伤害"], ["每点怒气", "per", "+%.1f%%"]],

		"vals": {"dmg": [70.0, 3.08], "cost": [20.0, 0.0], "low": [85.0, 0.0], "per": [0.3, 0.0]}},
	"fury": {"name": "怒斩", "short": "怒", "page": 0, "aim": "direction",
		"cost": "至少 20 怒气 · 一次花光",
		"desc": "花光所有怒气劈出一斧，怒气越多这一刀越重，能劈穿敌人的盾和格挡；劈死敌人时退回一半花掉的怒气。之后 4 秒你的护甲变成 0。拖动技能键选方向，点一下朝最近的敌人。",
		"grow": [["基础", "dmg", "%d%% 武器伤害"], ["每点怒气", "per", "+%.1f%% 武器伤害"]],
		"vals": {"dmg": [200.0, 8.8], "per": [5.0, 0.0], "min": [20.0, 0.0], "break": [4.0, 0.0], "refund": [50.0, 0.0]}},

	"howl": {"name": "挑衅", "short": "挑", "page": 1,
		"cost": "",
		"desc": "大吼一声激怒身边的敌人：普通敌人冲过来只打你，出手快一半；这段时间你的护甲提高。精英和 Boss 不会被激怒，但你照样加护甲。",
		"grow": [["激怒", "time", "%.1f 秒"], ["护甲", "armor", "+%d%%"], ["范围", "radius", "%.1f 格"], ["冷却", "cd", "%.1f 秒"]],
		"vals": {"time": [4.0, 0.1], "armor": [20.0, 0.5], "radius": [4.0, 0.1], "cd": [16.0, -0.3, 10.0]}},
	"warcry": {"name": "战吼", "short": "吼", "page": 1,
		"cost": "",
		"desc": "立刻获得一大截怒气，身边的敌人破甲：受到的所有伤害提高。",
		"grow": [["怒气", "rage", "+%d"], ["破甲", "vuln", "受到伤害 +%d%%"], ["持续", "time", "%.1f 秒"], ["冷却", "cd", "%.1f 秒"]],
		"vals": {"vuln": [15.0, 0.3], "time": [8.0, 0.2], "radius": [4.0, 0.0], "cd": [30.0, -0.5, 20.0], "rage": [25.0, 0.5]}},
	"war_shout": {"name": "震吼", "short": "震", "page": 1,
		"cost": "",
		"desc": "一声震吼，伤害身边一圈敌人，全部晕眩。",
		"grow": [["伤害", "dmg", "%d%% 武器伤害"], ["晕眩", "stun", "%.2f 秒"], ["冷却", "cd", "%.1f 秒"]],
		"vals": {"dmg": [90.0, 3.96], "stun": [1.2, 0.05], "radius": [4.0, 0.05], "cd": [12.0, -0.2, 8.0]}},
	"scavenge": {"name": "搜刮", "short": "搜", "page": 1,
		"cost": "冷却 3 秒",
		"desc": "对着身边刚死的敌人吼一声，每具尸体有几率再掉一次东西。每具尸体只能搜一次，死了几秒以后就搜不了了。",
		"grow": [["几率", "chance", "%d%%"], ["范围", "radius", "%.1f 格"]],
		"vals": {"chance": [30.0, 2.0, 70.0], "radius": [4.0, 0.1], "cd": [3.0, 0.0]}},

	"m_sword": {"name": "剑专精", "short": "剑", "page": 2, "passive": true,
		"desc": "拿剑（单手剑、巨剑）时伤害和攻击速度提高；普通攻击和狂乱每砍中 4 刀，第 4 刀连砍两下。",
		"grow": [["伤害", "dmg", "+%d%%"], ["攻击速度", "spd", "+%.1f%%"]],
		"vals": {"dmg": [15.0, 0.66], "spd": [5.0, 0.5], "every": [4.0, 0.0]}},
	"m_axe": {"name": "斧专精", "short": "斧", "page": 2, "passive": true,
		"desc": "拿斧（单手斧、巨斧）时伤害和暴击率提高；暴击会让敌人破甲 4 秒（受到的所有伤害提高）。",
		"grow": [["伤害", "dmg", "+%d%%"], ["暴击率", "crit", "+%.1f%%"], ["暴击破甲", "vuln", "+%.1f%%"]],
		"vals": {"dmg": [15.0, 0.66], "crit": [3.0, 0.3], "vuln": [10.0, 0.5], "time": [4.0, 0.0]}},
	"m_mace": {"name": "锤专精", "short": "锤", "page": 2, "passive": true,
		"desc": "拿锤（单手锤、巨锤）时伤害提高，普通攻击打退得更远；被普通攻击打退的敌人撞到墙会晕，撞到别的敌人两个都晕。",
		"grow": [["伤害", "dmg", "+%d%%"], ["撞墙晕眩", "stun", "%.2f 秒"]],
		"vals": {"dmg": [15.0, 0.66], "stun": [0.6, 0.03], "knock": [20.0, 0.0]}},
	"pain_rage": {"name": "痛怒", "short": "痛", "page": 2, "passive": true,
		"desc": "挨打时获得怒气，伤得越重获得越多。",
		"grow": [["每掉 1% 生命", "mult", "%.1f 怒气"]],
		"vals": {"mult": [1.0, 0.1]}},
	"blood_rage": {"name": "血怒", "short": "血", "page": 2, "passive": true,
		"desc": "生命越低，伤害和生命偷取越高；生命见底时最高。",
		"grow": [["伤害", "dmg", "最多 +%d%%"], ["生命偷取", "leech", "最多 %.1f%%"]],
		"vals": {"dmg": [30.0, 1.32], "leech": [3.0, 0.3]}},
	"unbroken": {"name": "不倒", "short": "倒", "page": 2, "passive": true,
		"desc": "受到致命伤时留下 1 点生命，接下来一小会儿不会受伤。之后要过很久才能再触发（左上角显示还要多久）。",
		"grow": [["不会受伤", "inv", "%.2f 秒"], ["冷却", "cd", "%d 秒"]],
		"vals": {"inv": [2.0, 0.05], "cd": [120.0, -3.0, 60.0]}},
	"iron_bone": {"name": "铁骨", "short": "骨", "page": 2, "passive": true,
		"desc": "生命上限和护甲提高。被敌人近身打中时，反弹伤害给它：护甲挡掉的越多，反弹越疼。",
		"grow": [["生命上限", "life", "+%.1f%%"], ["护甲", "armor", "+%d%%"], ["反弹", "thorns", "护甲减伤 × %d%% 武器伤害"]],
		"vals": {"life": [8.0, 1.5], "armor": [15.0, 3.0], "thorns": [100.0, 10.0]}},
}


const SCRIPTS := {
	"attack": "res://game/actors/player/skills/basic_attack.gd", "bash": "res://game/actors/player/skills/bash.gd",
	"frenzy": "res://game/actors/player/skills/frenzy.gd", "chain_axe": "res://game/actors/player/skills/chain_axe.gd",
	"leap": "res://game/actors/player/skills/leap.gd", "execute": "res://game/actors/player/skills/execute.gd",
	"slam": "res://game/actors/player/skills/slam.gd", "whirlwind": "res://game/actors/player/skills/whirlwind.gd",
	"fury": "res://game/actors/player/skills/fury.gd", "howl": "res://game/actors/player/skills/howl.gd",
	"warcry": "res://game/actors/player/skills/warcry.gd", "war_shout": "res://game/actors/player/skills/war_shout.gd",
	"scavenge": "res://game/actors/player/skills/scavenge.gd",
}


static func passive_mods(level_of: Callable, kind: String) -> Dictionary:
	var out := {"phys_pct": 0.0, "atk_speed": 0.0, "crit_chance": 0.0, "life_pct": 0.0, "armor_pct": 0.0}
	var m := "m_" + kind
	var lv := int(level_of.call(m))
	if lv > 0:
		out.phys_pct += SkillDefs.value(m, "dmg", lv)
		if kind == "sword":
			out.atk_speed += SkillDefs.value(m, "spd", lv)
		elif kind == "axe":
			out.crit_chance += SkillDefs.value(m, "crit", lv)
	lv = int(level_of.call("iron_bone"))
	if lv > 0:
		out.life_pct += SkillDefs.value("iron_bone", "life", lv)
		out.armor_pct += SkillDefs.value("iron_bone", "armor", lv)
	return out
