class_name ButtonLayout


const MOVABLE: Array[StringName] = [&"stick", &"attack", &"skill_1", &"skill_2", &"skill_3", &"skill_4", &"skill_5", &"pickup", &"talk"]
const NAMES := {&"stick": "摇杆", &"attack": "攻击", &"skill_1": "技能 1", &"skill_2": "技能 2",
	&"skill_3": "技能 3", &"skill_4": "技能 4", &"skill_5": "技能 5", &"potion": "药水", &"pickup": "拾取", &"talk": "交谈"}
const CFG := "user://settings.cfg"
const SECTION := "button_layout"


const ATTACK_R := 38.0
const ATTACK_IN := Vector2(136.0, 104.0)
const SKILL_R := 28.0
const SKILL_CENTER_IN := Vector2(136.0, 104.0)
const SKILL_ARC := 90.0
const SKILL_ANGLES := [156.0, 196.0, 236.0, 276.0, 316.0]
const POTION_R := 19.0
const POTION_IN := Vector2(35.0, 207.0)
const STICK_R := 44.0
const STICK_IN := Vector2(153.0, 130.0)
const ACTION_R := 20.0
const PICKUP_IN := Vector2(50.0, 104.0)
const TALK_IN := Vector2(50.0, 54.0)
const EDGE := 4.0

var options: GameOptions
var _custom: Dictionary


func _init(settings: GameOptions) -> void:
	options = settings
	_custom = settings.button_positions


func radius(id: StringName) -> float:
	var s := options.f(&"button_scale")
	match id:
		&"stick": return STICK_R * s
		&"attack": return ATTACK_R * s
		&"potion": return POTION_R * s
		&"pickup", &"talk": return ACTION_R * s
	return SKILL_R * s


func default_center(id: StringName, vs: Vector2) -> Vector2:
	var s := options.f(&"button_scale")
	var arc := Vector2(vs.x - SKILL_CENTER_IN.x * s, vs.y - SKILL_CENTER_IN.y * s)
	match id:
		&"stick": return Vector2(STICK_IN.x * s, vs.y - STICK_IN.y * s)
		&"attack": return Vector2(vs.x - ATTACK_IN.x * s, vs.y - ATTACK_IN.y * s)
		&"potion": return Vector2(vs.x - POTION_IN.x * s, vs.y - POTION_IN.y * s)
		&"pickup": return Vector2(vs.x - PICKUP_IN.x * s, vs.y - PICKUP_IN.y * s)
		&"talk": return Vector2(vs.x - TALK_IN.x * s, vs.y - TALK_IN.y * s)
	var i := MOVABLE.find(id) - 2
	return arc + Vector2.from_angle(deg_to_rad(SKILL_ANGLES[i])) * SKILL_ARC * s


func center(id: StringName, vs: Vector2) -> Vector2:
	_load()
	var p := default_center(id, vs)
	if _custom.has(id):
		var e: Array = _custom[id]
		p = Vector2(float(e[1]) if int(e[0]) == 0 else vs.x - float(e[1]), vs.y - float(e[2]))
		p = clamp_center(p, radius(id), vs)
	return mirror(p, vs)


func mirror(p: Vector2, vs: Vector2) -> Vector2:
	return Vector2(vs.x - p.x, p.y) if options.b(&"left_hand") else p


func clamp_center(p: Vector2, r: float, vs: Vector2) -> Vector2:
	return Vector2(clampf(p.x, r + EDGE, vs.x - r - EDGE), clampf(p.y, r + EDGE, vs.y - r - EDGE)).round()


func is_custom() -> bool:
	_load()
	return not _custom.is_empty()


func save(centers: Dictionary, vs: Vector2) -> void:
	_custom.clear()
	for id in centers:
		var p := mirror(centers[id], vs)
		if p.distance_to(default_center(id, vs)) < 1.0:
			continue
		var right := p.x > vs.x * 0.5
		_custom[id] = [1 if right else 0, vs.x - p.x if right else p.x, vs.y - p.y]
	_write()


func reset() -> void:
	_custom.clear()
	_write()


func fixed_rects(vs: Vector2) -> Array[Rect2]:
	var s := options.f(&"button_scale")
	var m := 28.0 * s
	var out: Array[Rect2] = [Rect2(4, 4, 196, 44)]
	var w := 6.0 + (m + 4.0) * Hud.MENU_LABELS.size()
	out.append(Rect2(vs.x - w, 0, w, 6.0 + m + 6.0 + 64.0 + 4.0))
	var pr := radius(&"potion")
	var pc := center(&"potion", vs)
	out.append(Rect2(pc - Vector2(pr, pr), Vector2(pr, pr) * 2.0))
	out.append(Hud.auto_pick_rect(vs, s))
	return out


func _load() -> void:
	if options.layout_loaded or not options.persistent:
		return
	options.layout_loaded = true
	var cfg := ConfigFile.new()
	if cfg.load(CFG) != OK or not cfg.has_section(SECTION):
		return
	for key in cfg.get_section_keys(SECTION):
		var v: Variant = cfg.get_value(SECTION, key)
		if StringName(key) in MOVABLE and v is Array and v.size() == 3:
			_custom[StringName(key)] = v


func _write() -> void:
	options.layout_loaded = true
	if not options.persistent:
		options.changed.emit(&"button_layout")
		return
	var cfg := ConfigFile.new()
	cfg.load(CFG)
	if cfg.has_section(SECTION):
		cfg.erase_section(SECTION)
	for id in _custom:
		cfg.set_value(SECTION, String(id), _custom[id])
	cfg.save(CFG)
	options.changed.emit(&"button_layout")
