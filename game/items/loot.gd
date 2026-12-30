class_name Loot


const PityCounter = preload("res://framework/progression/pity_counter.gd")
const WeightedRoll = preload("res://framework/progression/weighted_roll.gd")
const PITY_QUALITY := {"set": 4, "unique": 3}
const MF_K := {"unique": 250.0, "set": 500.0, "rare": 600.0}

var _owner: WeakRef
var session: CharacterSession:
	get: return _owner.get_ref()

var key_affixes := false
var tier := 0
var act := 0
var keys := false
static var _pool_n := {}

const DROP_BASE_MAX := 70
const ILVL_MAX := 75

const DROP_SPREAD := [10.0, 10.0, 10.0, 10.0, 10.0, 10.0, 6.0, 4.0, 2.5, 1.2, 0.5]


func _init(active: CharacterSession) -> void:
	_owner = weakref(active)


static func drop_ilvl(level: int, rng: RandomNumberGenerator) -> int:
	var base := clampi(level, 1, DROP_BASE_MAX)
	var off := WeightedRoll.pick_index(DROP_SPREAD, rng)
	return clampi(base + off - (DROP_SPREAD.size() - 1) / 2, 1, ILVL_MAX)


func roll(table_name: String, ilvl: int, mf: float, rng: RandomNumberGenerator) -> Array:
	ilvl = mini(ilvl, Progression.MAX_LEVEL)
	var data: Dictionary = Items.table("loot")
	var t: Dictionary = data.tables.get(table_name, {})
	if t.is_empty():
		return []
	var out: Array = []
	var quality: String = t.get("quality", "monster")
	for i in int(t.picks):
		_pick(t.entries, data, quality, ilvl, mf, rng, out)

	match String(t.get("guarantee", "")):
		"item":
			if not out.any( func(d): return d.type == "item"):
				var gl := drop_ilvl(ilvl, rng)
				var it := make_item(gl, quality, mf, rng, 0, "", true)
				if it.is_empty() or _culled(it, rng):
					it = make_item(gl, quality, mf, rng, 1, "", true)
				if not it.is_empty():
					out.append({"type": "item", "item": it})
		"rare_item":
			if not out.any( func(d): return d.type == "item" and int(d.item.quality) >= 2):
				out.append({"type": "item", "item": make_item(drop_ilvl(ilvl, rng), quality, mf, rng, 2, "", true)})


	var br: Dictionary = data.get("rules", {}).get("boss", {})
	for key in ["exclusive", "favored"]:
		var chance := float(t.get(key + "_chance", br.get(key, 0.15)))
		for uid in t.get(key, []):
			var u := Items.unique(String(uid))
			if int(u.get("req_level", 1)) > ilvl + 3:
				continue
			if rng.randf() < chance:
				out.append({"type": "item", "item": Items.make(u.base, 3, drop_ilvl(ilvl, rng), rng, {"unique_id": uid}, session)})


	if keys:
		for e in t.get("tier_mats", []):
			if rng.randf() < float(e[1]):
				out.append({"type": "material", "id": String(e[0])})
	for e in t.get("set_drops", []):
		var p := Items.set_piece(String(e[0]))
		if not p.is_empty() and int(p.get("req_level", 1)) <= ilvl + 3 and rng.randf() < float(e[1]):
			out.append({"type": "item", "item": Items.make(String(p.base), 4, drop_ilvl(ilvl, rng), rng, {"set_piece": String(e[0])}, session)})
	for e in t.get("mat_drops", []):
		if rng.randf() < float(e[1]):
			out.append({"type": "material", "id": String(e[0])})
	return out


func _pick(entries: Array, data: Dictionary, quality: String, ilvl: int, mf: float, rng: RandomNumberGenerator, out: Array) -> void:
	var what := _weighted(entries, rng)
	match what:
		"none":
			pass
		"gold":
			var g: Dictionary = data.gold
			out.append({"type": "gold", "amount": roundi(rng.randi_range(int(g.min), int(g.max)) * pow(float(g.per_level), maxi(ilvl, 1) - 1))})
		"potion":
			out.append({"type": "potion"})
		"item":
			var it := make_item(drop_ilvl(ilvl, rng), quality, mf, rng, 0, "", true)
			if not it.is_empty() and not _culled(it, rng):
				out.append({"type": "item", "item": it})
		"mats":
			var am: Array = data.get("rules", {}).get("act_mats", [])
			var kinds: Array = am[act] if act >= 0 and act < am.size() else data.tables.mats.entries
			var id := _material(_weighted(kinds, rng), data, ilvl, rng)
			if id != "":
				out.append({"type": "material", "id": id})


func make_item(ilvl: int, quality_table: String, mf: float, rng: RandomNumberGenerator, min_quality := 0, slot := "", drop := false) -> Dictionary:
	ilvl = clampi(ilvl, 1, ILVL_MAX)
	var chances: Dictionary = Items.table("loot").quality.get(quality_table, {})
	var step: Dictionary = Items.table("loot").get("rules", {}).get("tier_step", {}) if drop and tier > 0 else {}
	var q := 0
	for pair in [["unique", 3], ["set", 4], ["rare", 2], ["magic", 1]]:
		var c := float(chances.get(pair[0], 0.0)) * maxf(1.0 + float(step.get(pair[0], 0.0)) * tier, 0.0)
		if pair[1] >= 3:
			c *= pool_factor(pair[1], ilvl, slot)
		if MF_K.has(pair[0]):
			c *= 1.0 + mf * MF_K[pair[0]] / (mf + MF_K[pair[0]]) / 100.0
		if rng.randf() < c:
			q = pair[1]
			break
	q = maxi(q, min_quality)
	if q >= 3:
		var sp := Items.pick_special(q, ilvl, rng, slot, false, session.inventory_cache)
		if not sp.is_empty():
			return Items.make(String(sp.base), q, ilvl, rng, sp, session)
		q = 2
	var b := Items.pick_base(ilvl, rng, slot, q == 0, session.class_id())
	if b == "":
		return {}
	return Items.make(b, q, ilvl, rng, {}, session)


func boss_pity(drops: Array, ilvl: int, rng: RandomNumberGenerator, save: Dictionary) -> void:
	_apply_pity(drops, mini(ilvl, Progression.MAX_LEVEL), rng, save)


func pity_bump(ilvl: int, rng: RandomNumberGenerator, save: Dictionary) -> Array:
	var drops := []
	_apply_pity(drops, mini(ilvl, Progression.MAX_LEVEL), rng, save)
	return drops


func _apply_pity(drops: Array, level: int, rng: RandomNumberGenerator, save: Dictionary) -> void:
	var thresholds: Dictionary = Items.table("loot").get("rules", {}).get("boss_pity", {})
	var counters: Dictionary = save.get_or_add("boss_pity", {})
	var received := func(key):
		for drop in drops:
			if drop.get("type") == "item" and int(drop.item.get("quality", 0)) == PITY_QUALITY[key]:
				return true
		return false
	var eligible := func(key): return not Items.special_pool(PITY_QUALITY[key], level).is_empty()
	var grant := func(key):
		var quality := int(PITY_QUALITY[key])
		var special := Items.pick_special(quality, level, rng, "", false, session.inventory_cache)
		if special.is_empty():
			return false
		var item := Items.make(String(special.base), quality, drop_ilvl(level, rng), rng, special, session)
		drops.append({"type": "item", "item": item})
		return true
	PityCounter.advance(counters, thresholds, PITY_QUALITY.keys(), received, eligible, grant)


func pool_factor(quality: int, ilvl: int, slot := "") -> float:
	var key := "%d_%d_%s" % [quality, ilvl, slot]
	if not _pool_n.has(key):
		_pool_n[key] = Items.special_pool(quality, ilvl, slot).size()
	var n := int(_pool_n[key])
	if n <= 0:
		return 0.0
	var sp: Dictionary = Items.table("loot").get("rules", {}).get("special", {})
	var kind := "unique" if quality == 3 else "set"
	var lo := float(sp.get("story_min_pool", {}).get(kind, 0)) if tier <= 0 else 0.0
	return maxf(float(n), lo) / maxf(float(sp.get(kind + "_ref", n)), 1.0)


func _culled(it: Dictionary, rng: RandomNumberGenerator) -> bool:
	if int(it.get("q", 0)) != 0 or not (it.get("socket_ids", []) as Array).is_empty():
		return false
	var keep: Array = Items.table("loot").get("rules", {}).get("plain_white", [1.0, 1.0])
	return rng.randf() >= float(keep[0 if tier <= 0 else 1])


static func _material(kind: String, data: Dictionary, ilvl: int, rng: RandomNumberGenerator) -> String:
	match kind:
		"rune_low":
			var pool: Array = Items.table("runes").filter( func(r): return int(r.drop_level) <= ilvl and r.grade == "低")
			return String(pool[rng.randi() % pool.size()].id) if not pool.is_empty() else ""
		"rune_high":
			var hp: Array = []
			for r in Items.table("runes"):
				if int(r.drop_level) <= ilvl and (r.grade == "中" or r.grade == "高"):
					hp.append([String(r.id), 3 if r.grade == "中" else 1])
			return _weighted(hp, rng) if not hp.is_empty() else _material("rune_low", data, ilvl, rng)
		"gem_chipped":
			var pool: Array = Items.table("gems").filter( func(g): return int(g.grade) == 1)
			return String(pool[rng.randi() % pool.size()].id)
		"essence":
			return _weighted(data.essence, rng)
	return ""


static func _weighted(entries: Array, rng: RandomNumberGenerator) -> String:
	return WeightedRoll.pick(entries, rng)
