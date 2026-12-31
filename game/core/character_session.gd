class_name CharacterSession
extends RefCounted

signal saving

const Journal = preload("res://framework/quests/quest_journal.gd")

const Endgame = preload("res://game/core/endgame_rewards.gd")
const QuestBook = preload("res://game/quests/quests.gd")

var options: GameOptions
var offers := RewardOffers.new()
var closed := false
var skill_page := 0
var quests: QuestBook
var loot: Loot
var _characters: Callable
var hero: Dictionary
var region: StringName
var profile: Dictionary
var journal: Journal
var stock: Array = []
var inventory_cache: Dictionary = {}
var _dirty: Callable
var _save: Callable


func _init(character: Dictionary, account: Dictionary, dirty := Callable(), save := Callable(), characters := Callable(), settings: GameOptions = null) -> void:
	options = settings if settings != null else GameOptions.new()
	_characters = characters
	quests = QuestBook.new(self)
	loot = Loot.new(self)
	hero = character
	profile = account
	_dirty = dirty
	_save = save
	var story: Dictionary = {} if hero.is_empty() else hero.get_or_add("progress", {}).get_or_add("0", {})
	journal = Journal.new(story, not hero.is_empty())
	journal.changed.connect(_on_progress)


func inventory() -> Dictionary:
	if inventory_cache.is_empty():
		inventory_cache = Items._load(hero, profile)
	return inventory_cache


func _on_progress(_kind: StringName, _key: String, _value: Variant) -> void:
	mark_dirty()


func mark_dirty() -> void:
	if _dirty.is_valid():
		_dirty.call()


func save() -> void:
	if _save.is_valid():
		_save.call()


func list_characters() -> Array:
	return _characters.call() if _characters.is_valid() else []


func material_count(id: String) -> int:
	return Items.material_count(id, inventory().materials)


func add_material(id: String, amount: int) -> void:
	Items.add_material(id, amount, inventory().materials)


func close() -> void:
	closed = true
	_characters = Callable()
	journal.close()
	_dirty = Callable()
	_save = Callable()


func discount() -> float:
	var id: StringName = {1: &"apprentice", 2: &"last_cargo", 3: &"stand_in", 4: &"last_cargo"}.get(int(hero.get("act", 1)), &"")
	if id == &"" or journal.state(id) != "done":
		return 0.0
	return float(QuestDefs.QUESTS[id].get("reward", {}).get("discount", 0.0))


func class_id() -> String:
	return ClassDefs.DEFAULT if hero.is_empty() else ClassDefs.id_of(hero)


func skill_rank(id: String, bonus: Dictionary = {}) -> int:
	var info: Dictionary = ClassDefs.skills(class_id()).LIST.get(id, {})
	if info.get("basic", false):
		return 1
	if hero.is_empty():
		return options.i(&"skill_level")
	return int(hero.get("skills", {}).get(id, 0)) + int(bonus.get(id, 0))


func floor_flooded(id: StringName) -> bool:
	var f := int(RegionDefs.get_def(id).get("floor", 0))
	return f > 0 and tier() == 0 and int(progress().get("manor_floor", 1)) > f


func tier() -> int:
	return Endgame.tier(hero)


func tier_open() -> int:
	return Endgame.tier_open(hero)


func level_open_abyss() -> bool:
	if hero.is_empty() or tier_open() < 1 or tier_open() >= Tiers.ABYSS:
		return false
	if int(hero.get("level", 1)) < Tiers.ABYSS_OPEN_LEVEL:
		return false
	hero.tier_open = Tiers.ABYSS
	save()
	return true


func tier_name(t := -1) -> String:
	return Tiers.tier_name(tier() if t < 0 else t)


func abyss_best() -> int:
	return Endgame.abyss_best(hero)


func note_abyss(lay: int) -> void:
	Endgame.note_abyss(hero, profile, lay)


func boss_power(kind: StringName) -> int:
	return int((hero.get("boss_power", {}) as Dictionary).get(String(kind), 0))


func alloc_power(kind: StringName, n: int) -> int:
	if n > 0:
		n = mini(n, power_free())
	else:
		n = maxi(n, - boss_power(kind))
	if n == 0:
		return 0
	var d: Dictionary = hero.get_or_add("boss_power", {})
	d[String(kind)] = boss_power(kind) + n
	if int(d[String(kind)]) <= 0:
		d.erase(String(kind))
	hero.power_free = power_free_exact() - n
	return n


func reset_power() -> int:
	var n := power_spent()
	hero.boss_power = {}
	hero.power_free = power_free_exact() + n
	return n


func power_free() -> int:
	return floori(power_free_exact() + 0.0001)


func power_free_exact() -> float:
	return Endgame.power_free_exact(hero)


func add_power(x: float) -> void:
	Endgame.add_power(hero, x)


func power_spent() -> int:
	var n := 0
	for k in hero.get("boss_power", {}):
		n += boss_power(StringName(k))
	return n


func power_total() -> int:
	return power_spent() + power_free()


func power_recent_count(kind: StringName) -> int:
	return Endgame.power_recent_count(hero, kind)


func power_variety(kind: StringName) -> float:
	return Endgame.power_variety(hero, kind)


func note_power_kill(kind: StringName) -> void:
	Endgame.note_power_kill(hero, kind)


func power_mods() -> Dictionary:
	return Endgame.power_mods(hero)


func abyss_challenge(lay: int) -> bool:
	return Endgame.abyss_challenge(hero, lay)


func abyss_fail() -> int:
	return Endgame.abyss_fail(hero)


func abyss_chances() -> int:
	return Endgame.abyss_chances(hero)


func abyss_records() -> Dictionary:
	var recs: Dictionary = (profile.get("abyss_records", {}) as Dictionary).duplicate(true)
	if not hero.is_empty() and not hero.get("temp", false):
		var cls := String(hero.get("class", ""))
		var b := abyss_best()
		if b > int((recs.get(cls, {}) as Dictionary).get("layer", -1)):
			recs[cls] = {"layer": b, "name": String(hero.get("name", ""))}
	return recs


func tier_cleared(t: int) -> bool:
	return Endgame.tier_cleared(hero, t)


func is_bonus(area: StringName) -> bool:
	return tier() > 0 and String(area) in hero.get("bonus_maps", [])


func progress() -> Dictionary:
	return hero.progress["0"]


func has_surface_visit(area: StringName) -> bool:
	return not hero.is_empty() and String(area) in progress().get("surface_visits", [])


func remember_surface_visit(area: StringName) -> void:
	if hero.is_empty() or has_surface_visit(area):
		return
	progress().get_or_add("surface_visits", []).append(String(area))
	mark_dirty()


func map_fog(grid: MapGrid) -> PackedByteArray:
	var bits := _map_fog_bits(grid)
	var seen := PackedByteArray()
	if not bits.is_empty():
		seen.resize(grid.size.x * grid.size.y)
		for i in seen.size():
			seen[i] = (bits[i >> 3] >> (i & 7)) & 1
	return seen


func remember_map_fog(grid: MapGrid, seen: PackedByteArray) -> void:
	if hero.is_empty() or tier() != 0 or RegionDefs.act_of(grid.region) != 0 or seen.size() != grid.size.x * grid.size.y:
		return
	var bits := _map_fog_bits(grid)
	if bits.is_empty():
		bits.resize((seen.size() + 7) >> 3)
	var changed := false
	for i in seen.size():
		var mask := 1 << (i & 7)
		if seen[i] and (bits[i >> 3] & mask) == 0:
			bits[i >> 3] |= mask
			changed = true
	if changed:
		var fog: Dictionary = progress().get_or_add("map_fog", {})
		fog[String(grid.region)] = {"layout": _fog_layout(grid), "bits": Marshalls.raw_to_base64(bits)}
		mark_dirty()


func _map_fog_bits(grid: MapGrid) -> PackedByteArray:
	if hero.is_empty() or tier() != 0 or RegionDefs.act_of(grid.region) != 0:
		return PackedByteArray()
	var fog: Dictionary = progress().get("map_fog", {}).get(String(grid.region), {})
	if fog.is_empty():
		return PackedByteArray()
	var bits := Marshalls.base64_to_raw(String(fog.get("bits", "")))
	if fog.get("layout", "") == _fog_layout(grid):
		return bits if bits.size() == ((grid.size.x * grid.size.y + 7) >> 3) else PackedByteArray()
	return _migrate_surface_fog(grid, fog, bits)


func _migrate_surface_fog(grid: MapGrid, fog: Dictionary, bits: PackedByteArray) -> PackedByteArray:
	if grid.layout_revision != ActOneSurface.REVISION or bits.is_empty():
		return PackedByteArray()
	var old_bounds := ActOneSurface.previous_bounds(grid)
	var old_layout := "%d/%d/%d/%d" % [ActOneSurface.PREVIOUS_REVISION, grid.seed, old_bounds.size.x, old_bounds.size.y]
	if fog.get("layout", "") != old_layout or bits.size() != ((old_bounds.get_area() + 7) >> 3):
		return PackedByteArray()
	var overlap := old_bounds.intersection(Rect2i(grid.origin_cell, grid.size))
	var migrated := PackedByteArray()
	migrated.resize((grid.size.x * grid.size.y + 7) >> 3)
	for y in range(overlap.position.y, overlap.end.y):
		var old_index := (y - old_bounds.position.y) * old_bounds.size.x + overlap.position.x - old_bounds.position.x
		var new_index := (y - grid.origin_cell.y) * grid.size.x + overlap.position.x - grid.origin_cell.x
		for x in overlap.size.x:
			var src := old_index + x
			var dst := new_index + x
			if (bits[src >> 3] & (1 << (src & 7))) != 0:
				migrated[dst >> 3] |= 1 << (dst & 7)
	fog.layout = _fog_layout(grid)
	fog.bits = Marshalls.raw_to_base64(migrated)
	mark_dirty()
	return migrated


func _fog_layout(grid: MapGrid) -> String:
	return "%d/%d/%d/%d" % [grid.layout_revision, grid.seed, grid.size.x, grid.size.y]


func waypoint_active(area: StringName) -> bool:
	return String(area) in progress().get_or_add("waypoints", [])


func map_cleared(area: StringName) -> bool:
	return not hero.is_empty() and String(area) in progress().get("cleared", [])


func mark_cleared(area: StringName) -> void:
	if hero.is_empty() or map_cleared(area):
		return
	(progress().get_or_add("cleared", []) as Array).append(String(area))
	save()


func activate_waypoint(area: StringName) -> bool:
	if hero.is_empty() or waypoint_active(area):
		return false
	progress().get_or_add("waypoints", []).append(String(area))
	save()
	return true
