class_name SkillDefs


const MAX_LEVEL := 20

static var _cache := {}


static func table(cls := "") -> GDScript:
	return ClassDefs.skills(cls)


static func pages(cls := "") -> Array:
	return table(cls).PAGES


static func page_ids(cls := "") -> Array:
	return table(cls).PAGE_IDS


static func basic_id(cls := "") -> String:
	return table(cls).ATTACK


static func scripts(cls := "") -> Dictionary:
	return table(cls).SCRIPTS


static func info(id: String) -> Dictionary:
	var t := table()
	if t.LIST.has(id):
		return t.LIST[id]
	for k in ClassDefs.ids():
		var other := ClassDefs.skills(k)
		if other.LIST.has(id):
			return other.LIST[id]
	return {}


static func owns(id: String, cls := "") -> bool:
	return table(cls).LIST.has(id)


static func display_name(id: String) -> String:
	return String(info(id).get("name", id))


static func is_passive(id: String) -> bool:
	return info(id).get("passive", false)


static func is_basic(id: String) -> bool:
	return info(id).get("basic", false)


static func _cls(cls: String) -> String:
	return cls if ClassDefs.LIST.has(cls) else ClassDefs.id_of()


static func all_ids(with_basic := false, cls := "") -> Array:
	var c := _cls(cls)
	var key := "%s:all%s" % [c, "+" if with_basic else ""]
	if not _cache.has(key):
		var out: Array = []
		for page in page_ids(c):
			for id in page:
				if with_basic or not is_basic(id):
					out.append(id)
		_cache[key] = out
	return _cache[key]


static func active_ids(cls := "") -> Array:
	var c := _cls(cls)
	var key := c + ":active"
	if not _cache.has(key):
		_cache[key] = all_ids(true, c).filter( func(id): return not is_passive(id))
	return _cache[key]


static func passive_ids(cls := "") -> Array:
	var c := _cls(cls)
	var key := c + ":passive"
	if not _cache.has(key):
		_cache[key] = all_ids(false, c).filter( func(id): return is_passive(id))
	return _cache[key]


static func value(id: String, key: String, lv: int) -> float:
	var v: Array = info(id).get("vals", {}).get(key, [0.0, 0.0])
	var r := float(v[0]) + float(v[1]) * lv
	if v.size() > 2:
		r = maxf(r, float(v[2])) if float(v[1]) < 0.0 else minf(r, float(v[2]))
	return r


static func points(session: CharacterSession, id: String) -> int:
	return int(session.hero.get("skills", {}).get(id, 0))


static func level_of(session: CharacterSession, id: String, bonus: Dictionary = {}) -> int:
	return session.skill_rank(id, bonus)


static func weapon_kind(art: String) -> String:
	if "axe" in art:
		return "axe"
	if "mace" in art or "maul" in art:
		return "mace"
	return "sword"


static func passive_mods(level_of: Callable, kind: String, cls := "") -> Dictionary:
	return table(cls).passive_mods(level_of, kind)


static func grow_text(session: CharacterSession, id: String, row: Array, lv: int) -> String:
	var v := value(id, String(row[1]), lv)
	if row.size() > 3 and String(row[3]) == "mana":
		v = mana_points(session, v)
	return String(row[2]) % v


static func mana_points(session: CharacterSession, pct: float) -> float:
	var r: Dictionary = ClassDefs.def(session.class_id()).resource
	var lv := int(session.hero.get("level", 1))
	return pct / 100.0 * (float(r.base) + float(r.per_level) * (lv - 1))
