class_name AbyssConfig


const PATH := "res://data/abyss.txt"

const DEFAULT_LEVELS := {0: 45, 15: 70}


const DEFAULT_LIFE_STEPS := [[16, 20, 9.0], [21, 25, 7.0], [26, 30, 5.0], [31, 40, 4.0], [41, 60, 3.0]]
const DEFAULT_DMG_STEPS := [[16, 20, 14.0], [21, 25, 11.0], [26, 30, 9.0], [31, 40, 7.0], [41, 60, 6.0]]
const DEFAULT_BAND := 5
const DEFAULT_GROW := 0.0
const DEFAULT_FARM := {1: Vector2i(7, 11), 2: Vector2i(5, 7), 3: Vector2i(3, 5), 4: Vector2i(2, 3), 5: Vector2i(1, 2)}
const DEFAULT_RECORD := Vector2i(7, 11)
const DEFAULT_CHANCES := 5
const MULT_CAP := 1e+15


const DEFAULT_VARIETY_N := 9
const DEFAULT_VARIETY := [100.0, 50.0, 30.0, 20.0, 10.0]


const DEFAULT_POWERS := [
	[&"dark_god", "暗黑之力", [["phys_pct", 0.03], ["spell_dmg", 0.03], ["minion_dmg", 0.03]]],
	[&"tide_lord", "潮汐之力", [["life_pct", 0.02], ["minion_life", 0.03], ["regen_pct", 0.02]]],
	[&"vasily", "风雪之力", [["move_speed", 0.005], ["armor_pct", 0.03], ["cooldown", 0.003]]],
	[&"fire_demon", "火焰之力", [["burn_dmg", 0.03], ["area_dmg", 0.03], ["res_fire", 0.01]]],
	[&"water_lord", "流水之力", [["cost_reduction", 0.005], ["duration", 0.02], ["block", 0.005]]],
	[&"ancient_berserker", "狂战之力", [["atk_speed", 0.005], ["crit_dmg", 0.03], ["shout_time", 0.02]]],
	[&"evil_warlock", "邪术之力", [["cast_speed", 0.005], ["curse_area", 0.02], ["curse_time", 0.02]]],
	[&"ice_demon", "寒冰之力", [["freeze_chance", 0.005], ["proj_dmg", 0.03], ["res_cold", 0.01]]],
	[&"plague_mage", "瘟疫之力", [["dot_dmg", 0.03], ["res_poison", 0.01], ["minion_leech", 0.002]]],
	[&"fallen_king", "王者之力", [["life_steal", 0.002], ["res_all", 0.005], ["magic_find", 0.05]]],
]

const POWER_STATS := ["phys_pct", "spell_dmg", "minion_dmg", "proj_dmg", "area_dmg", "dot_dmg", "burn_dmg", "crit_dmg", "crit_chance",
	"atk_speed", "cast_speed", "minion_speed", "life_pct", "minion_life", "armor_pct", "block", "res_all", "res_fire", "res_cold",
	"res_light", "res_poison", "life_steal", "minion_leech", "regen_pct", "cost_reduction", "cooldown", "duration", "freeze_chance",
	"curse_area", "curse_time", "shout_time", "move_speed", "magic_find", "gold_find", "extra_drop"]
static var problems: Array[String] = []
static var _loaded := false
static var _levels := {}


static var _curves := {}
const CURVES := ["life", "dmg"]
static var _powers: Array = []
static var _farm := {}
static var _record := DEFAULT_RECORD
static var _chances := DEFAULT_CHANCES
static var _variety_n := DEFAULT_VARIETY_N
static var _variety: Array = DEFAULT_VARIETY.duplicate()


static func level(layer: int) -> int:
	_load()
	var keys: Array = _levels.keys()
	keys.sort()
	layer = maxi(layer, 0)
	if layer <= int(keys[0]):
		return int(_levels[keys[0]])
	for i in range(1, keys.size()):
		var a := int(keys[i - 1])
		var b := int(keys[i])
		if layer <= b:
			return roundi(lerpf(float(_levels[a]), float(_levels[b]), float(layer - a) / float(b - a)))
	return int(_levels[keys[keys.size() - 1]])


static func step(layer: int, which := "life") -> float:
	_load()
	var c: Dictionary = _curves[which]
	var steps: Array = c.steps
	if layer <= 0 or steps.is_empty():
		return 0.0
	var last: Array = steps[0]
	for s: Array in steps:
		if layer >= int(s[0]) and layer <= int(s[1]):
			return float(s[2])
		if int(s[1]) > int(last[1]):
			last = s
	if layer <= int(last[1]):
		return 0.0
	var bands := ceili(float(layer - int(last[1])) / float(maxi(int(c.band), 1)))
	return float(last[2]) + float(c.grow) * bands


static func mult(layer: int, which := "life") -> float:
	_load()
	layer = maxi(layer, 0)
	var m: Array = _curves[which].mult
	while m.size() <= layer:
		var n := m.size()
		m.append(minf(float(m[n - 1]) * (1.0 + step(n, which) / 100.0), MULT_CAP))
	return float(m[layer])


static func life_mult(layer: int) -> float:
	return mult(layer, "life")


static func dmg_mult(layer: int) -> float:
	return mult(layer, "dmg")


static func _curve(steps: Array, band: int, grow: float) -> Dictionary:
	return {"steps": steps.duplicate(true), "band": band, "grow": grow, "mult": [1.0]}


static func power_kinds() -> Array:
	_load()
	return _powers.map( func(p: Array) -> StringName: return p[0])


static func power_of(kind: StringName) -> Dictionary:
	_load()
	for p: Array in _powers:
		if p[0] == kind:
			return {"name": p[1], "stats": p[2]}
	return {}


static func stat_name(stat: String) -> String:
	return "生命" if stat == "life_pct" else String(Items.stat_info(stat)[0])


static func stat_line(stat: String, v: float) -> String:
	var n := "%.3f" % v
	n = n.rstrip("0").rstrip(".")
	return "%s %s%s%%" % [stat_name(stat), "-" if stat == "cost_reduction" else "+", n]


static func farm_range(gap: int) -> Vector2i:
	_load()
	return _farm.get(gap, Vector2i.ZERO)


static func farm_gaps() -> int:
	_load()
	var n := 0
	for g: int in _farm:
		n = maxi(n, g)
	return n


static func record_range() -> Vector2i:
	_load()
	return _record


static func chances() -> int:
	_load()
	return _chances


static func variety_n() -> int:
	_load()
	return _variety_n


static func variety_mult(count: int) -> float:
	_load()
	if _variety.is_empty():
		return 1.0
	return clampf(float(_variety[mini(count, _variety.size() - 1)]) / 100.0, 0.0, 1.0)


static func variety_table() -> Array:
	_load()
	return _variety.duplicate()


static func pts(x: float) -> String:
	var s := "%.1f" % x
	return s.trim_suffix(".0")


static func roll(r: Vector2i) -> int:
	return randi_range(r.x, r.y) if r.y > 0 else 0


static func reload() -> void:
	_loaded = false
	problems.clear()


static func _load() -> void:
	if _loaded:
		return
	_loaded = true
	_levels = DEFAULT_LEVELS.duplicate()
	for w in CURVES:
		_curves[w] = _curve(DEFAULT_LIFE_STEPS if w == "life" else DEFAULT_DMG_STEPS, DEFAULT_BAND, DEFAULT_GROW)
	_powers = DEFAULT_POWERS.duplicate(true)
	_farm = DEFAULT_FARM.duplicate()
	_record = DEFAULT_RECORD
	_chances = DEFAULT_CHANCES
	_variety_n = DEFAULT_VARIETY_N
	_variety = DEFAULT_VARIETY.duplicate()
	if FileAccess.file_exists(PATH):
		_read(PATH)


static func use_text(text: String) -> void:
	reload()
	_load()
	for w in CURVES:
		_curves[w] = _curve(DEFAULT_LIFE_STEPS if w == "life" else DEFAULT_DMG_STEPS, DEFAULT_BAND, DEFAULT_GROW)
	_parse(text)


static func _read(path: String) -> void:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		_problem("%s 打不开，全用默认值" % path.get_file())
		return
	_parse(f.get_as_text())


static func _parse(all_text: String) -> void:
	var sec := ""
	var n := 0
	var levels := {}
	var parsed := {}
	for w in ["both", "life", "dmg"]:
		parsed[w] = {"steps": [], "band": DEFAULT_BAND, "grow": 0.0, "has_grow": false}
	var farm := {}
	var variety := {}
	for raw in all_text.split("\n"):
		n += 1
		var line := raw.strip_edges().trim_prefix("").strip_edges()
		if line == "" or line.begins_with(";") or line.begins_with("；") or line.begins_with("#"):
			continue
		if line.begins_with("[") or line.begins_with("【"):
			sec = line.trim_prefix("[").trim_prefix("【").trim_suffix("]").trim_suffix("】").strip_edges()
			continue
		line = line.replace("＝", "=").replace("，", ",").replace("：", ":").replace("；", ";")
		var eq := line.find("=")
		if eq < 0:
			_problem("第 %d 行「%s」：没有等号，没用上" % [n, line])
			continue
		var key := line.substr(0, eq).strip_edges().replace(" ", "")
		var text := line.substr(eq + 1).strip_edges()
		var cut := text.find(";")
		if cut >= 0:
			text = text.substr(0, cut).strip_edges()
		var bad := "第 %d 行 %s = %s：" % [n, key, text]
		match sec:
			"怪物等级":
				var lay := _first_int(key)
				if lay < 0 or not text.is_valid_int():
					_problem(bad + "要写成「第15层 = 70」，没用上")
					continue
				levels[lay] = text.to_int()
			"怪物每层加强", "怪物每层加血量", "怪物每层加伤害":
				var pc: Dictionary = parsed[{"怪物每层加强": "both", "怪物每层加血量": "life", "怪物每层加伤害": "dmg"}[sec]]
				if key.begins_with("往后每"):
					var band := _first_int(key)
					if band <= 0 or not text.is_valid_float():
						_problem(bad + "要写成「往后每5层多 = 4」，没用上")
						continue
					pc.band = band
					pc.grow = text.to_float()
					pc.has_grow = true
					continue
				var r := _range(key)
				if r == Vector2i(-1, -1) or not text.is_valid_float():
					_problem(bad + "要写成「16-30 = 10」（第 16～30 层每层 +10%），没用上")
					continue
				(pc.steps as Array).append([r.x, r.y, text.to_float()])
			"拿力的点数", "深渊之力":
				if key == "每点加成":
					_problem(bad + "这一项不用了：每个 Boss 的力加什么、加多少写在 [各个Boss的力]")
					continue
				var r := _range(text)
				if r == Vector2i(-1, -1):
					_problem(bad + "要写成「7-11」，没用上")
					continue
				if key == "打通新的一层":
					_record = r
				elif key.begins_with("差") and _first_int(key) > 0:
					farm[_first_int(key)] = r
				else:
					_problem(bad + "没有这一项（名字写错了？），没用上")
			"挑战":
				if key == "刷几次必须挑战" and text.is_valid_int():
					_chances = maxi(text.to_int(), 0)
				else:
					_problem(bad + "要写成「刷几次必须挑战 = 5」，没用上")
			"各个Boss的力":
				_read_power(key, text, bad)
			"不同的Boss":
				if key == "最近几次" and text.is_valid_int() and text.to_int() >= 1:
					_variety_n = text.to_int()
				elif key.begins_with("打过") and _first_int(key) >= 0 and text.is_valid_float():
					variety[_first_int(key)] = clampf(text.to_float(), 0.0, 100.0)
				else:
					_problem(bad + "要写成「最近几次 = 9」或者「打过2次 = 30」，没用上")
			_:
				_problem(bad + "不在认识的段里（[怪物等级]、[怪物每层加血量]、[怪物每层加伤害]、[拿力的点数]、[挑战]、[不同的Boss]、[各个Boss的力]），没用上")
	if not levels.is_empty():
		_levels = levels
	for w in CURVES:
		var src: Dictionary = parsed[w]
		if (src.steps as Array).is_empty() and not src.has_grow:
			src = parsed.both
		if (src.steps as Array).is_empty() and not src.has_grow:
			continue
		_curves[w] = _curve(src.steps, int(src.band), float(src.grow) if src.has_grow else 0.0)
	if not farm.is_empty():
		_farm = farm
	if not variety.is_empty():
		var top := 0
		for k: int in variety:
			top = maxi(top, k)
		var list: Array = []
		var last := 100.0
		for i in top + 1:
			last = float(variety.get(i, last))
			list.append(last)
		_variety = list


static func _read_power(key: String, text: String, bad: String) -> void:
	var kind := StringName(key)
	if not MonsterDefs.DEFS.has(kind):
		kind = &""
		for k: StringName in MonsterDefs.DEFS:
			if String(MonsterDefs.DEFS[k].get("name", "")).replace(" ", "") == key and MonsterDefs.DEFS[k].get("boss", false):
				kind = k
				break
	if kind == &"":
		_problem(bad + "没有叫「%s」的 Boss，没用上" % key)
		return
	if text in ["没有", "无", "不给"]:
		_powers = _powers.filter( func(p: Array) -> bool: return p[0] != kind)
		return
	var colon := text.find(":")
	if colon <= 0:
		_problem(bad + "要写成「火焰之力：燃烧伤害 0.03，范围伤害 0.03」，没用上")
		return
	var pname := text.substr(0, colon).strip_edges()
	var stats: Array = []
	for part in text.substr(colon + 1).replace("、", ",").split(",", false):
		var it := part.strip_edges()
		var i := it.length()
		while i > 0 and "0123456789.+%".contains(it[i - 1]):
			i -= 1
		var sname := it.substr(0, i).strip_edges().replace("%", "").replace(" ", "")
		var num := it.substr(i).replace("+", "").replace("%", "")
		var stat := _power_stat(sname)
		if stat == "" or not num.is_valid_float():
			_problem(bad + "「%s」看不懂（要写成「燃烧伤害 0.03」，属性只能是百分比的那些），这一项没用上" % it)
			continue
		stats.append([stat, num.to_float()])
	if stats.is_empty():
		_problem(bad + "一个属性都没认出来，还用原来的")
		return
	for p: Array in _powers:
		if p[0] == kind:
			p[1] = pname
			p[2] = stats
			return
	_powers.append([kind, pname, stats])


static func _power_stat(n: String) -> String:
	if n in POWER_STATS:
		return n
	if n in ["生命", "生命上限"]:
		return "life_pct"
	if n in ["法力消耗", "消耗"]:
		return "cost_reduction"
	for k: String in POWER_STATS:
		if Items.STATS.has(k) and String(Items.STATS[k][0]) == n:
			return k
	return ""


static func _first_int(s: String) -> int:
	var digits := ""
	for ch in s:
		if ch >= "0" and ch <= "9":
			digits += ch
		elif digits != "":
			break
	return digits.to_int() if digits != "" else -1


static func _range(s: String) -> Vector2i:
	var t := s.replace(" ", "")
	for d in ["～", "~", "到", "－", "—", "至"]:
		t = t.replace(d, "-")
	var parts := t.split("-", false)
	if parts.size() == 1 and parts[0].is_valid_int():
		return Vector2i(parts[0].to_int(), parts[0].to_int())
	if parts.size() != 2 or not parts[0].is_valid_int() or not parts[1].is_valid_int():
		return Vector2i(-1, -1)
	var a := parts[0].to_int()
	var b := parts[1].to_int()
	return Vector2i(mini(a, b), maxi(a, b))


static func _problem(text: String) -> void:
	problems.append(text)
	push_warning("深渊配置 abyss.txt：" + text)
