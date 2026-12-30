class_name MageSkills


const PAGES := ["火焰", "冰霜", "闪电", "秘法"]
const ATTACK := "magic_bolt"
const SANDBOX_SLOTS := ["magic_bolt", "fireball", "frost_nova", "chain_lightning", "meteor", "teleport"]
const PAGE_IDS := [
	["magic_bolt", "fireball", "flame_jet", "meteor", "combust"],
	["frost_nova", "ice_turret", "ice_prison", "ice_lance"],
	["chain_lightning", "static_field", "thunderstorm", "teleport"],
	["mana_shield", "warmth", "resonance", "alternation"],
]

const LIST := {

	"magic_bolt": {"name": "魔弹", "short": "弹", "page": 0, "basic": true, "tags": ["投射", "连发"],
		"cost": "不花法力 · 打中回一点法力",
		"desc": "射出一发会拐弯的魔弹，自己追最近的敌人，按住一直射。基础技能，一直会，不用加点。",
		"vals": {"dmg": [70.0, 0.0], "mana": [4.4, 0.0]}},
	"fireball": {"name": "火球", "short": "火", "page": 0, "aim": "direction", "elem": "fire", "tags": ["投射", "范围"],
		"cost": "法力很高",
		"desc": "射出一颗火球，打中敌人炸开一小圈，炸到的敌人都点燃一层；已经在烧的点燃两层。拖动技能键选方向，点一下朝最近的敌人。",
		"grow": [["伤害", "dmg", "%d%%"], ["暴击率", "crit", "+%d%%"], ["爆炸范围", "radius", "%.2f 格"], ["法力", "cost", "%d", "mana"]],
		"vals": {"dmg": [294.525, 12.9591], "radius": [1.6, 0.02], "cost": [43.0, 0.65], "crit": [10.0, 2.0, 40.0]}},
	"flame_jet": {"name": "烈焰喷射", "short": "喷", "page": 0, "aim": "hold", "elem": "fire", "tags": ["持续", "近距"],
		"cost": "按住一直花很多法力",
		"desc": "按住朝前喷火，烧到的敌人一直掉血，有几率点燃。越喷越旺：一直按着，2 秒内伤害涨到刚开始的 2 倍，松手就回去。喷不远，要贴近；可以边喷边走，朝目标喷。",
		"grow": [["每秒伤害", "dmg", "%d%%"], ["暴击率", "crit", "+%d%%"], ["距离", "range", "%.2f 格"], ["点燃几率", "burn", "%d%%"], ["每秒法力", "cost", "%d", "mana"]],
		"vals": {"dmg": [428.4, 18.8496], "range": [3.0, 0.03], "burn": [25.0, 1.0, 50.0], "cost": [67.0, 1.0], "crit": [10.0, 2.0, 40.0]}},
	"meteor": {"name": "流星", "short": "星", "page": 0, "aim": "point", "elem": "fire", "tags": ["范围", "冷却"],
		"cost": "法力极高",
		"desc": "召下一颗流星，1.2 秒后才砸到落点，砸中的敌人受到很高的伤害、点燃，普通敌人被砸倒一会儿；地上留一片火，站在上面的敌人一直掉血，每秒多点燃一层。落点周围 3 格里还会一颗接一颗随机砸下 5 颗，每颗都一样。拖动技能键选落点，点一下砸最近的敌人。",
		"grow": [["伤害", "dmg", "%d%%"], ["暴击率", "crit", "+%d%%"], ["范围", "radius", "%.2f 格"], ["地上的火", "fire", "每秒 %d%%"], ["冷却", "cd", "%.1f 秒"]],


		"vals": {"dmg": [289.17, 12.72348], "radius": [1.8, 0.03], "fire": [93.7125, 4.12335], "time": [3.0, 0.1],
			"cost": [72.0, 1.08], "cd": [7.0, -0.1, 5.5], "crit": [10.0, 2.0, 40.0]}},
	"combust": {"name": "燃尽", "short": "燃", "page": 0, "elem": "fire", "tags": ["范围", "冷却"],
		"cost": "法力中等",
		"desc": "把身边所有敌人身上的燃烧一次引爆：每层燃烧炸一下（能暴击），还没烧完的燃烧一次烧完，炸到旁边的敌人。被炸死的敌人再炸一圈，把旁边的点燃引爆，一个接一个（一次最多连 8 下）。每引爆一层回一点法力。引爆以后燃烧就没了。",
		"grow": [["每层", "dmg", "%d%%"], ["暴击率", "crit", "+%d%%"], ["范围", "radius", "%.1f 格"], ["溅到旁边", "splash", "%d%%"]],


		"vals": {"dmg": [58.905, 2.59182], "radius": [4.0, 0.05], "splash": [50.0, 1.0, 70.0],
			"cost": [34.0, 0.5], "cd": [3.0, 0.0], "crit": [10.0, 2.0, 40.0]}},

	"frost_nova": {"name": "冰霜新星", "short": "霜", "page": 1, "elem": "cold", "tags": ["范围", "冷却"],
		"cost": "法力中等",
		"desc": "身边炸开一圈寒气，伤害低，有几率把敌人冻住；没冻住的变冰冷，走得慢。精英和 Boss 冻住的几率和时间都小得多。",
		"grow": [["伤害", "dmg", "%d%%"], ["冻住几率", "chance", "%d%%"], ["冻住", "freeze", "%.2f 秒"], ["范围", "radius", "%.2f 格"],
			["冷却", "cd", "%.1f 秒"]],

		"vals": {"dmg": [80.0, 3.52], "chance": [30.0, 1.5, 60.0], "freeze": [2.25, 0.075], "radius": [3.0, 0.04],
			"cost": [27.0, 0.4], "cd": [6.0, -0.1, 4.0]}},
	"ice_turret": {"name": "冰晶塔", "short": "塔", "page": 1, "aim": "point", "elem": "cold", "tags": ["召唤", "持续"],
		"cost": "法力中等",
		"desc": "在落点立一座冰晶，自己朝附近的敌人射冰片，每片都有几率冻住。最多同时立 2 座，再立就把最早那座换掉；你走远了它会化掉。拖动技能键选落点。",
		"grow": [["冰片伤害", "dmg", "%d%%"], ["冻住几率", "chance", "%d%%"], ["持续", "time", "%.1f 秒"], ["射得多快", "rate", "%.2f 秒一片"]],

		"vals": {"dmg": [23.0, 1.012], "chance": [12.0, 0.6, 30.0], "freeze": [1.5, 0.045], "time": [8.0, 0.25],
			"rate": [0.7, -0.01, 0.45], "range": [5.0, 0.0], "cost": [33.0, 0.5]}},
	"ice_prison": {"name": "冰牢", "short": "牢", "page": 1, "aim": "point", "elem": "cold", "tags": ["地面", "冷却"],
		"cost": "法力中等",
		"desc": "在落点升起一圈冰柱，把里面的敌人关住几秒，关住的不能走也不能出手。这不是冻住，火打进去也不会放出来。精英和 Boss 关得短。拖动技能键选落点。",
		"grow": [["关住", "time", "%.1f 秒"], ["范围", "radius", "%.2f 格"], ["冷却", "cd", "%.1f 秒"]],
		"vals": {"time": [3.5, 0.14], "radius": [1.8, 0.03], "cost": [38.0, 0.57], "cd": [10.0, -0.2, 6.0]}},
	"ice_lance": {"name": "冰锥", "short": "锥", "page": 1, "aim": "direction", "elem": "cold", "tags": ["投射"],
		"cost": "法力低",
		"desc": "射出一根冰锥，穿过一整排敌人。伤害很低，但打中冻住的敌人是好几倍，而且不会让它解冻；打中冰冷的敌人也多一些。拖动技能键选方向，点一下朝最近的敌人。",
		"grow": [["伤害", "dmg", "%d%%"], ["对冻住的", "mult", "× %.1f"], ["对冰冷的", "chill", "× %.2f"]],
		"vals": {"dmg": [62.0, 2.728], "mult": [3.0, 0.1], "cost": [14.0, 0.21], "chill": [1.5, 0.02]}},

	"chain_lightning": {"name": "连锁闪电", "short": "链", "page": 2, "elem": "light", "tags": ["投射", "连发"],
		"cost": "法力很低",
		"desc": "一道闪电打最近的敌人，再一个接一个跳到附近的敌人身上，打到的都会感电。感电的敌人挨打时，电会跳到旁边一个敌人身上。按住一直放；和普通攻击一样，攻击速度、施法速度都让它放得更快（加起来最多 +75%）。",
		"grow": [["伤害", "dmg", "%d%%"], ["打几个", "jumps", "%d 个"], ["跳多远", "jump", "%.1f 格"]],

		"vals": {"dmg": [70.0, 3.08], "jumps": [3.5, 0.05, 6.0], "jump": [5.0, 0.07], "range": [8.0, 0.0],
			"shock": [4.0, 0.0], "cost": [15.0, 0.22]}},
	"static_field": {"name": "静电力场", "short": "静", "page": 2, "elem": "light", "tags": ["范围", "冷却"],
		"cost": "法力很低",
		"desc": "很大一圈电场，按敌人现在的生命削掉一截：血越多削得越多，削不死人。对 Boss 只有一半。",
		"grow": [["削掉", "pct", "当前生命的 %d%%"], ["范围", "radius", "%.1f 格"]],
		"vals": {"pct": [20.0, 1.0, 40.0], "radius": [6.5, 0.05], "cost": [20.0, 0.3], "cd": [4.0, 0.0]}},
	"thunderstorm": {"name": "雷暴", "short": "暴", "page": 2, "elem": "light", "tags": ["持续", "自动"],
		"cost": "法力低",
		"desc": "头顶招来一团雷云跟着你走，一段时间里自己朝身边很大一圈里的敌人劈雷，劈到的会感电。再放一次是重新计时。",
		"grow": [["每道雷", "dmg", "%d%%"], ["持续", "time", "%d 秒"], ["多久一道", "interval", "%.2f 秒"]],

		"vals": {"dmg": [55.0, 2.42], "time": [20.0, 1.0], "interval": [1.0, -0.02, 0.6], "range": [8.0, 0.0],
			"shock": [4.0, 0.0], "cost": [44.0, 0.66], "cd": [1.0, 0.0]}},
	"teleport": {"name": "传送", "short": "传", "page": 2, "aim": "point", "elem": "light", "tags": ["位移", "冷却"],
		"cost": "冷却 3 秒",
		"desc": "瞬移到落点，能越过敌人，不能穿墙。打死感电的敌人时，冷却立刻好。拖动技能键选落点，点一下朝摇杆方向或面前。",
		"grow": [["距离", "range", "%.1f 格"]],
		"vals": {"range": [6.0, 0.1], "cost": [18.0, 0.27], "cd": [3.0, 0.0]}},

	"mana_shield": {"name": "法力护盾", "short": "盾", "page": 3, "tags": ["防御"],
		"cost": "法力中等",
		"desc": "一段时间里，受到的伤害有一部分先扣法力。法力扣光了就全扣生命。",
		"grow": [["先扣法力", "absorb", "%d%% 的伤害"], ["每点法力挡", "per", "%.1f 伤害"], ["持续", "time", "%d 秒"]],
		"vals": {"absorb": [40.0, 2.0, 70.0], "per": [2.0, 0.1], "time": [30.0, 1.0], "cost": [44.0, 0.66], "cd": [1.0, 0.0]}},
	"warmth": {"name": "温暖", "short": "暖", "page": 3, "passive": true,
		"desc": "法力回复加快。",
		"grow": [["法力回复", "regen", "+%d%%"]],
		"vals": {"regen": [25.0, 10.0]}},
	"resonance": {"name": "元素共鸣", "short": "鸣", "page": 3, "passive": true,
		"desc": "敌人身上的元素状态越多（燃烧、冰冷或冻住、感电），你的法术打它越疼。",
		"grow": [["每种状态", "dmg", "+%.1f%% 伤害"]],
		"vals": {"dmg": [8.0, 0.35]}},
	"alternation": {"name": "元素交替", "short": "替", "page": 3, "passive": true,
		"desc": "换一系施法（火、冰、电之间换）时，这一发的伤害提高。",
		"grow": [["这一发", "dmg", "+%d%% 伤害"]],
		"vals": {"dmg": [20.0, 0.88]}},
}

const SCRIPTS := {
	"magic_bolt": "res://game/actors/player/skills/mage/magic_bolt.gd",
	"fireball": "res://game/actors/player/skills/mage/fireball.gd",
	"flame_jet": "res://game/actors/player/skills/mage/flame_jet.gd",
	"meteor": "res://game/actors/player/skills/mage/meteor.gd",
	"combust": "res://game/actors/player/skills/mage/combust.gd",
	"frost_nova": "res://game/actors/player/skills/mage/frost_nova.gd",
	"ice_turret": "res://game/actors/player/skills/mage/ice_turret.gd",
	"ice_prison": "res://game/actors/player/skills/mage/ice_prison.gd",
	"ice_lance": "res://game/actors/player/skills/mage/ice_lance.gd",
	"chain_lightning": "res://game/actors/player/skills/mage/chain_lightning.gd",
	"static_field": "res://game/actors/player/skills/mage/static_field.gd",
	"thunderstorm": "res://game/actors/player/skills/mage/thunderstorm.gd",
	"teleport": "res://game/actors/player/skills/mage/teleport.gd",
	"mana_shield": "res://game/actors/player/skills/mage/mana_shield.gd",
}


static func passive_mods(_level_of: Callable, _kind: String) -> Dictionary:
	return {}
