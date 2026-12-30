class_name ClassDefs


const DEFAULT := "berserker"

const LIST := {
	"berserker": {
		"name": "狂战士", "tag": "近战 · 怒气",
		"blurb": "霜鬃部族最后的幸存者，循着先祖之灵的指引南下。贴身肉搏，越打越凶。",
		"names": [["霜", "雪", "寒", "裂", "断", "铁", "狼", "北", "朔", "苍"], ["牙", "鬃", "吼", "斧", "爪", "岩", "魂", "风", "刃", "骨"]],
		"story": "来自北方雪原的霜鬃部族。部族在黑暗大军的袭击中几乎被屠尽，先祖之灵指引最后的霜鬃之子南下，去封印之地寻找黑暗的源头。",
		"skills_hint": "19 个技能：重击、链斧、旋风斩、怒斩、震吼、战吼……全部 1 级就能学",
		"resource": {"name": "怒气", "color": Color(0.95, 0.5, 0.12), "base": 100.0, "per_level": 0.0, "regen": 0.0,
			"decay": 10.0, "decay_delay": 8.0, "potion": 30.0, "pct": false, "start": 0.0},
		"texture": "res://assets/placeholder/characters/berserker.png", "art_height": 26.0, "hand": Vector2(8, -11),
		"poses": "res://assets/placeholder/characters/berserker_%s.png",
		"pose_hand": {
			&"windup": Vector2(-12, -10), &"strike": Vector2(3, 1), &"crouch": Vector2(2, 3),
			&"roar": Vector2(-3, 1), &"hurt": Vector2(0, -5),

			&"throw": Vector2(5, -7), &"pull": Vector2(-5, -1), &"raise": Vector2(-11, -17), &"chop": Vector2(3, 5),
			&"howl": Vector2(1, -15), &"shout": Vector2(3, -2), &"stoop": Vector2(1, 6), &"backhand": Vector2(-12, -1),
		},
		"pose_body": {
			&"windup": Vector2(-1, 0), &"strike": Vector2(1, 1), &"crouch": Vector2(0, 3), &"hurt": Vector2(-1, 0),
			&"throw": Vector2(1, 0), &"pull": Vector2(-1, 0), &"raise": Vector2(0, -1), &"chop": Vector2(1, 2),
			&"howl": Vector2(0, -1), &"shout": Vector2(0, 2), &"stoop": Vector2(2, 3),
		},
		"intro": [["先祖之灵", "南方……黑暗在苏醒……"], ["先祖之灵", "去吧，霜鬃之子。去封印之地。"]],
		"weapons": ["sword", "axe", "mace"], "starter": {"weapon": "sword_1", "offhand": "buckler_1"},
	},

	"mage": {
		"name": "元素法师", "tag": "远程 · 法力",
		"blurb": "禁书库的学徒，带着导师留下的杖去找松动的封印。站得远远的，放火、冰、电。",
		"names": [["星", "青", "灰", "墨", "白", "云", "霁", "玄", "烛", "岚"], ["落", "砚", "烬", "羽", "塔", "渊", "焰", "霜", "弦", "笺"]],
		"story": "大城学院里看守禁书库的学徒。导师一辈子研究封印，被学院除了名，一年前留下一封信和一根杖走了：“四把锁在松动。学院不信我，你信。”",
		"skills_hint": "17 个技能：火球、流星、冰霜新星、冰锥、连锁闪电、传送……火、冰、电三系，全部 1 级就能学",
		"spell_mult": 1.3,

		"resource": {"name": "法力", "color": Color(0.25, 0.45, 1.0), "base": 50.0, "per_level": 3.0, "regen": 0.09,
			"decay": 0.0, "decay_delay": 0.0, "potion": 30.0, "pct": true, "start": 1.0},
		"texture": "res://assets/placeholder/characters/mage.png", "art_height": 26.0, "hand": Vector2(8, -11),
		"poses": "res://assets/placeholder/characters/mage_%s.png",
		"pose_hand": {&"raise": Vector2(2, -15), &"cast": Vector2(4, -3), &"channel": Vector2(4, -2), &"hurt": Vector2(0, -5)},
		"pose_body": {&"raise": Vector2(0, -1), &"cast": Vector2(1, 0), &"channel": Vector2(1, 0), &"hurt": Vector2(-1, 0)},


		"walk": {"lean": 0.0, "sway": 0.0, "feet": 1.0, "feet_rows": 2.0, "hat_row": 26.0, "hat_px": 1.0},
		"intro": [["导师的信", "南方的锁在松动。学院不信我，你信。"], ["导师的信", "带上我的杖，去封印之地。替我看一眼。"]],
		"weapons": ["staff", "wand", "orb"], "starter": {"weapon": "wand_1", "offhand": "orb_1"},
	},

	"necro": {
		"name": "死灵法师", "tag": "召唤 · 法力",
		"blurb": "墓园守夜人的传人，要让不肯躺下的死者重新安息。带一队骷髅替自己打。",
		"names": [["夜", "骨", "寂", "墓", "残", "幽", "冥", "枯", "暮", "孤"], ["巡", "语", "灯", "青", "烛", "渡", "碑", "鸦", "守", "眠"]],
		"story": "南方墓园守夜人一脉的传人，世代的活是让死者安息。最近死者不肯躺下了，师门让你去封印之地，查清是谁在搅动它们。",
		"skills_hint": "16 个技能：骷髅战士、骨魔像、骨矛、尸爆、伤害加深、尸变……召唤、白骨、诅咒三页，全部 1 级就能学",
		"resource": {"name": "法力", "color": Color(0.25, 0.45, 1.0), "base": 50.0, "per_level": 3.0, "regen": 0.1,
			"decay": 0.0, "decay_delay": 0.0, "potion": 30.0, "pct": true, "start": 1.0},
		"texture": "res://assets/placeholder/characters/necro.png", "art_height": 26.0, "hand": Vector2(8, -11),
		"poses": "res://assets/placeholder/characters/necro_%s.png",
		"pose_hand": {&"raise": Vector2(2, -15), &"cast": Vector2(4, -3), &"summon": Vector2(2, 5), &"hurt": Vector2(0, -5)},
		"pose_body": {&"raise": Vector2(0, -1), &"cast": Vector2(1, 0), &"summon": Vector2(1, 2), &"hurt": Vector2(-1, 0)},
		"intro": [["老守夜人", "死者不肯躺下了。"], ["老守夜人", "去封印之地，让他们重新安息。"]],
		"weapons": ["wand", "skull"], "starter": {"weapon": "wand_1", "offhand": "skull_1"},
	},
}

static var _tables := {}


static func id_of(c: Dictionary = {}) -> String:
	var k := String(c.get("class", DEFAULT))
	return k if LIST.has(k) else DEFAULT


static func def(cls := "") -> Dictionary:
	return LIST[cls if LIST.has(cls) else id_of()]


static func display_name(cls := "") -> String:
	return String(def(cls).name)


static func skills(cls := "") -> GDScript:
	if _tables.is_empty():
		_tables = {"berserker": BerserkerSkills, "mage": MageSkills, "necro": NecroSkills}
	return _tables[cls if _tables.has(cls) else id_of()]


static func ids() -> Array:
	return LIST.keys()


static func random_name(cls: String, taken: Callable) -> String:
	var parts: Array = def(cls).names
	var n := ""
	for i in 50:
		n = String(parts[0].pick_random()) + String(parts[1].pick_random())
		if not taken.call(n):
			return n
	return n + str(randi_range(2, 99))
