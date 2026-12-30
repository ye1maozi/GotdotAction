class_name NecroSkills


const PAGES := ["召唤", "白骨", "诅咒"]
const ATTACK := "bone_teeth"
const SANDBOX_SLOTS := ["bone_teeth", "raise_skeleton", "bone_golem", "bone_spear", "corpse_explosion", "amplify"]
const CORPSE_RANGE := 4.0
const PAGE_IDS := [
	["raise_skeleton", "raise_archer", "bone_golem", "sacrifice", "minion_mastery"],
	["bone_teeth", "bone_spear", "bone_spirit", "corpse_explosion", "soul_harvest"],
	["amplify", "decrepify", "thirst", "reanimate", "terror", "curse_reach"],
]

const LIST := {

	"raise_skeleton": {"fx": "spirit", "name": "骷髅战士", "short": "骷", "page": 0, "tags": ["召唤"],
		"cost": "法力中等 · 不要尸体",
		"desc": "在身边召出近战骷髅，按一下召到满为止（多召一只多花一份法力，法力不够就停），一直跟着你，被打死才没。已经满了再放，最早召的那只散掉、换一只满血的。不要尸体。",
		"grow": [["生命", "life", "%d%%"], ["每一下", "dmg", "法术伤害的 %d%%"], ["最多", "count", "%d 只"]],


		"vals": {"life": [75.0, 7.5], "dmg": [95.78, 4.22], "count": [7.0, 0.1, 10.0], "cost": [35.0, 0.53]}},
	"raise_archer": {"fx": "spirit", "name": "骷髅弓手", "short": "弓", "page": 0, "tags": ["召唤"],
		"cost": "法力中等 · 不要尸体",
		"desc": "在身边召出远程骷髅，按一下召到满为止（多召一只多花一份法力，法力不够就停），站在后面射箭，血薄。数量和骷髅战士分开算。不要尸体。\n技能 · 散射箭：每 10 秒一次，连射 3 轮，每轮 3 支箭扇形射出，每支和普通一箭一样疼。",
		"grow": [["生命", "life", "%d%%"], ["每一箭", "dmg", "法术伤害的 %d%%"], ["最多", "count", "%d 只"]],


		"vals": {"life": [43.75, 3.75], "dmg": [197.99, 8.706], "count": [1.0, 0.15, 2.0], "cost": [35.0, 0.53]}},
	"bone_golem": {"fx": "bone", "name": "骨魔像", "short": "魔", "page": 0, "tags": ["召唤"],
		"cost": "法力高 · 打碎后要冷却",
		"desc": "用白骨拼出一个大块头，只能有一个，再放是重召一个满血的。血很厚、走得慢、打得慢，每隔几秒捶一下地，让身边的普通怪只打它。被打碎以后要等一段时间才能再召。不要尸体。\n技能 · 雷霆一击：每 10 秒一次，天上一道雷劈下来，身边 2.5 格的敌人受到普通一下 2.5 倍的伤害。",
		"grow": [["生命", "life", "%d%%"], ["每一下", "dmg", "法术伤害的 %d%%"], ["打碎后冷却", "cd", "%.1f 秒"]],


		"vals": {"life": [312.5, 25.0], "dmg": [239.83, 10.552], "cd": [10.0, -0.2, 6.0], "cost": [73.0, 1.09]}},
	"sacrifice": {"fx": "bone", "name": "献祭", "short": "祭", "page": 0, "aim": "point", "tags": ["范围", "召唤"],
		"cost": "法力低",
		"desc": "离落点最近的一只自己的骷髅（不含骨魔像）当场炸开，伤到身边一圈的敌人，伤害按这只骷髅的最大生命算。炸完原地留下一堆白骨，算一具尸体。拖动技能键选落点，点一下选离你最近的骷髅。",
		"grow": [["伤害", "dmg", "骷髅最大生命的 %d%%"], ["范围", "radius", "%.2f 格"]],

		"vals": {"dmg": [64.0, 2.816], "radius": [2.0, 0.03], "cost": [14.5, 0.22], "cd": [0.8, 0.0]}},
	"minion_mastery": {"name": "亡灵精通", "short": "精", "page": 0, "passive": true,
		"desc": "所有召唤物（骷髅、骨魔像、尸变站起来的骷髅）的生命和伤害提高。",
		"grow": [["生命", "life", "+%d%%"], ["伤害", "dmg", "+%d%%"]],
		"vals": {"life": [20.0, 4.0], "dmg": [15.0, 0.66]}},

	"bone_teeth": {"fx": "bone", "name": "骨牙", "short": "牙", "page": 1, "basic": true, "tags": ["投射", "连发"],
		"cost": "不花法力",
		"desc": "朝面前喷一把骨牙，几颗一起呈扇形飞出去，射得不远；每颗单独算伤害，贴脸几颗全中，离远了只中一两颗。按住一直喷。基础技能，一直会，不用加点。",
		"vals": {"dmg": [27.0, 0.0], "count": [4.0, 0.0]}},
	"bone_spear": {"fx": "bone", "name": "骨矛", "short": "矛", "page": 1, "aim": "direction", "tags": ["投射"],
		"cost": "法力中等",
		"desc": "射出一根骨矛，飞得快、射得远，穿过一整条线上所有的敌人。白骨能劈穿敌人的举盾格挡和血盾。拖动技能键选方向，点一下朝最近的敌人。",
		"grow": [["伤害", "dmg", "%d%%"], ["法力", "cost", "%d", "mana"]],
		"vals": {"dmg": [200.0, 8.8], "cost": [26.0, 0.39]}},
	"bone_spirit": {"fx": "spirit", "name": "骨灵", "short": "灵", "page": 1, "tags": ["投射"],
		"cost": "法力高",
		"desc": "放出一团骨灵，飞得很慢，自己去追最近的敌人，目标死了就换下一个；打中炸开一小圈，单下伤害最高。慢，要提前放。",
		"grow": [["伤害", "dmg", "%d%%"], ["炸开", "radius", "%.2f 格"], ["法力", "cost", "%d", "mana"]],
		"vals": {"dmg": [300.0, 13.2], "radius": [1.3, 0.02], "cost": [40.0, 0.6]}},
	"corpse_explosion": {"fx": "toxic", "name": "尸爆", "short": "爆", "page": 1, "aim": "point", "tags": ["范围", "尸体"], "corpse": true,
		"cost": "一具尸体 · 法力中等",
		"desc": "引爆一具尸体，炸一圈。伤害按那只怪的最大生命算，精英的尸体炸得更疼（最多按普通怪的 2 倍算）；和你自己的法术伤害无关，只吃范围和诅咒。拖动技能键选落点，点一下炸离你最近的尸体。",
		"grow": [["伤害", "pct", "尸体最大生命的 %d%%"], ["范围", "radius", "%.2f 格"]],
		"vals": {"pct": [47.0, 2.07, 80.0], "radius": [2.2, 0.04], "cost": [20.0, 0.3]}},
	"soul_harvest": {"name": "收魂", "short": "魂", "page": 1, "passive": true,
		"desc": "身边有敌人死的时候回法力，不管是谁杀的（你、骷髅、尸爆都算）。",
		"grow": [["每死一个", "mana", "回 %.1f 法力"]],
		"vals": {"mana": [5.8, 0.9]}},

	"amplify": {"fx": "blood", "name": "伤害加深", "short": "伤", "page": 2, "aim": "point", "tags": ["诅咒"],
		"cost": "法力低",
		"desc": "落点一圈的敌人挂上诅咒：受到的所有伤害提高，你、召唤物、雇佣兵打它都算。一个敌人同时只挂一个诅咒，后挂的顶掉前面的。",
		"grow": [["受到伤害", "amp", "+%d%%"], ["持续", "time", "%.1f 秒"]],
		"vals": {"amp": [15.0, 0.6, 30.0], "time": [8.0, 0.4], "radius": [2.5, 0.05], "cost": [17.5, 0.26]}},
	"decrepify": {"fx": "bone", "name": "衰老", "short": "衰", "page": 2, "aim": "point", "tags": ["诅咒"],
		"cost": "法力低",
		"desc": "落点一圈的敌人挂上诅咒：走得慢、出手慢，打人疼得少。一个敌人同时只挂一个诅咒。",
		"grow": [["变慢", "slow", "%d%%"], ["持续", "time", "%.1f 秒"]],
		"vals": {"slow": [35.0, 1.0, 60.0], "time": [6.0, 0.3], "radius": [2.5, 0.05], "cost": [23.5, 0.35]}},
	"thirst": {"fx": "blood", "name": "饥渴", "short": "渴", "page": 2, "aim": "point", "tags": ["诅咒"],
		"cost": "法力低",
		"desc": "落点一圈的敌人挂上诅咒：谁打中它，谁就按打出的伤害回一点生命，你、召唤物、雇佣兵都算。一个敌人同时只挂一个诅咒。",
		"grow": [["回血", "leech", "伤害的 %.1f%%"], ["持续", "time", "%.1f 秒"]],
		"vals": {"leech": [8.0, 0.6, 25.0], "time": [8.0, 0.4], "radius": [2.5, 0.05], "cost": [17.5, 0.26]}},
	"reanimate": {"fx": "spirit", "name": "尸变", "short": "变", "page": 2, "aim": "point", "tags": ["诅咒"],
		"cost": "法力低",
		"desc": "落点一圈的敌人挂上诅咒：挂着诅咒死掉的，过一会儿自己站起来，变成你的骷髅，打一会儿就散，散了不留尸体。站起来的骷髅不花尸体、不占骷髅战士的名额，同时最多 2 只。一个敌人同时只挂一个诅咒。",
		"grow": [["站多久", "last", "%.1f 秒"], ["生命", "life", "%d%%"], ["每一下", "dmg", "法术伤害的 %d%%"]],


		"vals": {"time": [8.0, 0.4], "last": [10.0, 0.5], "life": [75.0, 7.5], "dmg": [130.5, 5.735],
			"radius": [2.5, 0.05], "cost": [23.5, 0.35]}},
	"terror": {"fx": "magic", "name": "恐慌", "short": "慌", "page": 2, "aim": "point", "tags": ["诅咒", "冷却"],
		"cost": "法力低",
		"desc": "落点一圈的普通敌人挂上诅咒：掉头逃跑，逃跑时不出手。精英和 Boss 不怕，挂上了也只是占着诅咒的位子。一个敌人同时只挂一个诅咒。",
		"grow": [["逃跑", "time", "%.1f 秒"], ["范围", "radius", "%.2f 格"], ["冷却", "cd", "%.1f 秒"]],
		"vals": {"time": [3.0, 0.1], "radius": [2.5, 0.05], "cost": [23.5, 0.35], "cd": [12.0, -0.2, 8.0]}},
	"curse_reach": {"name": "诅咒延伸", "short": "延", "page": 2, "passive": true,
		"desc": "诅咒落点那一圈更大，挂的时间更长。",
		"grow": [["范围", "area", "+%d%%"], ["持续", "time", "+%d%%"]],
		"vals": {"area": [15.0, 3.0], "time": [15.0, 3.0]}},
}

const SCRIPTS := {
	"bone_teeth": "res://game/actors/player/skills/necro/bone_teeth.gd",
	"raise_skeleton": "res://game/actors/player/skills/necro/raise.gd",
	"raise_archer": "res://game/actors/player/skills/necro/raise.gd",
	"bone_golem": "res://game/actors/player/skills/necro/raise.gd",
	"sacrifice": "res://game/actors/player/skills/necro/sacrifice.gd",
	"bone_spear": "res://game/actors/player/skills/necro/bone_spear.gd",
	"bone_spirit": "res://game/actors/player/skills/necro/bone_spirit.gd",
	"corpse_explosion": "res://game/actors/player/skills/necro/corpse_explosion.gd",
	"amplify": "res://game/actors/player/skills/necro/curse.gd",
	"decrepify": "res://game/actors/player/skills/necro/curse.gd",
	"thirst": "res://game/actors/player/skills/necro/curse.gd",
	"reanimate": "res://game/actors/player/skills/necro/curse.gd",
	"terror": "res://game/actors/player/skills/necro/curse.gd",
}


static func passive_mods(_level_of: Callable, _kind: String) -> Dictionary:
	return {}
