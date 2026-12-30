class_name CampaignStore
extends Node

const Endgame = preload("res://game/core/endgame_rewards.gd")


signal recovered(char_name: String)

const SAVE_VERSION := 5
const MAX_CHARS := 4
const AUTOSAVE := 30.0
const DELETED_KEEP_DAYS := 7
const REQUIRED := ["id", "class", "level", "save_version"]

var profile := {}
var options := GameOptions.new()
var session := CharacterSession.new({}, {}, Callable(), Callable(), Callable(), options)
var current: Dictionary:
	get: return session.hero
var corrupted: Array[String] = []

var _dirty := false
var _since_save := 0.0
var _said_saved := false


var launch_n := 0
var launch_prev := ""

static var sim_sandbox := false
static var sim_abs_broken := false
var _said_copy := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	CrashTrail.start()
	_purge_deleted()
	reload()
	_self_check()


func _self_check() -> void:
	var lf := FileAccess.open("user://launches.txt", FileAccess.READ)
	if lf != null:
		var parts := lf.get_as_text().split("|")
		lf.close()
		launch_n = int(parts[0]) if parts.size() > 0 else 0
		launch_prev = parts[1] if parts.size() > 1 else ""
	launch_n += 1
	var wf := FileAccess.open("user://launches.txt", FileAccess.WRITE)
	if wf != null:
		wf.store_string("%d|%s" % [launch_n, Time.get_datetime_string_from_system(false, true)])
		wf.close()
	var listed := Array(DirAccess.get_files_at("user://")).filter( func(f): return String(f).begins_with("char_") and String(f).ends_with(".json"))
	var line := "存档自检：%s · 第 %d 次启动 · 目录里列出角色存档 %d 个 · 档案里记着 %d 个 · 档案%s" % [OS.get_user_data_dir(), launch_n, listed.size(),
		(profile.get("char_ids", []) as Array).size(), "在" if FileAccess.file_exists("user://profile.json") else "不在"]
	print("[存档] ", line)
	CrashTrail.note(line)


func reload() -> void:
	session.close()
	_dirty = false
	profile = _read_json("user://profile.json")
	if profile.is_empty():
		profile = _read_json("user://profile.json.tmp")
		if not profile.is_empty():
			CrashTrail.note("存档：profile.json 读不出来，用 profile.json.tmp")
	if profile.is_empty():
		profile = _read_json("user://profile.json.bak")
		if not profile.is_empty():
			CrashTrail.note("存档：profile.json 读不出来，用 profile.json.bak")
	if profile.is_empty():
		profile = {save_version = SAVE_VERSION, stash = {pages = 1, items = []}, codex = {}, last_char = ""}
	session = CharacterSession.new({}, profile, Callable(), Callable(), list_characters, options)


func _process(delta: float) -> void:
	CrashTrail.tick(delta)
	if current.is_empty():
		return
	current.play_time = float(current.get("play_time", 0.0)) + delta
	_since_save += delta
	if _dirty and _since_save >= AUTOSAVE:
		save_current()


func _notification(what: int) -> void:

	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_current()
		CrashTrail.running(false)
	elif what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_APPLICATION_FOCUS_IN:
		CrashTrail.running(true)


func _exit_tree() -> void:
	CrashTrail.stop()


func save_files() -> Array:
	var out := {}
	for f in _ls("user://"):
		out[String(f)] = true
	var ids: Array = (profile.get("char_ids", []) as Array).duplicate()
	if String(profile.get("last_char", "")) != "":
		ids.append(String(profile.last_char))
	if not current.is_empty() and not current.get("temp", false):
		ids.append(String(current.get("id", "")))
	for id in ids:
		for ext in ["", ".bak", ".tmp"]:
			var f := "char_%s.json%s" % [String(id), ext]
			if not out.has(f) and FileAccess.file_exists("user://" + f):
				out[f] = true
	for f in ["profile.json", "profile.json.bak"]:
		if not out.has(f) and FileAccess.file_exists("user://" + f):
			out[f] = true
	return out.keys()


func known_ids() -> Array:
	var ids := {}
	for f: String in save_files():
		for ext in [".json", ".json.bak", ".json.tmp"]:
			if f.begins_with("char_") and f.ends_with(ext):
				ids[f.trim_prefix("char_").trim_suffix(ext)] = true
	return ids.keys()


static func _ls(dir: String) -> PackedStringArray:
	return PackedStringArray() if sim_sandbox else DirAccess.get_files_at(dir)


static func _rename(from: String, to: String) -> int:
	return OK if sim_sandbox else move_file(from, to)


static func move_file(from: String, to: String) -> int:
	var d := DirAccess.open(from.get_base_dir())
	if d != null and d.rename(from, to) == OK:
		return OK
	return FAILED if sim_abs_broken else DirAccess.rename_absolute(from, to)


static func copy_file(from: String, to: String) -> int:
	var d := DirAccess.open(from.get_base_dir())
	if d != null and d.copy(from, to) == OK:
		return OK
	return FAILED if sim_abs_broken else DirAccess.copy_absolute(from, to)


func list_characters() -> Array:
	var out: Array = []
	corrupted.clear()
	var ids := {}
	for f: String in save_files():
		for ext in [".json", ".json.bak", ".json.tmp"]:
			if f.begins_with("char_") and f.ends_with(ext):
				ids[f.trim_prefix("char_").trim_suffix(ext)] = true
	for id in profile.get("char_ids", []):
		var p := "user://char_%s.json" % String(id)
		if FileAccess.file_exists(p) or FileAccess.file_exists(p + ".bak") or FileAccess.file_exists(p + ".tmp"):
			ids[String(id)] = true
	for id: String in ids:
		if not FileAccess.file_exists("user://char_%s.json" % id):
			_rescue(id)
		var data := load_character(id)
		if data.is_empty():
			corrupted.append("char_%s.json" % id)
		else:
			out.append(data)
	if not corrupted.is_empty():
		CrashTrail.note("存档：%d 个读不出来 %s" % [corrupted.size(), ", ".join(corrupted)])
	out.sort_custom( func(a, b): return float(a.created) < float(b.created))
	return out


func _rescue(id: String) -> void:
	var path := "user://char_%s.json" % id
	for src: String in [path + ".tmp", path + ".bak"]:
		var data := _read_json(src)
		if _valid(data) and copy_file(src, path) == OK:
			CrashTrail.note("存档：char_%s.json 没了，用 %s 找回" % [id, src.get_extension()])
			recovered.emit(String(data.get("name", id)))
			return


func load_character(id: String) -> Dictionary:
	var path := "user://char_%s.json" % id
	var data := _read_json(path)
	if _valid(data):
		var up := _upgraded(data, id, "正式档")
		if not up.is_empty():
			return up
	var bak := _read_json(path + ".bak")
	if _valid(bak):
		var up := _upgraded(bak, id, ".bak")
		if not up.is_empty():
			recovered.emit(String(bak.get("name", id)))
			return up
	var saved := _rescue_broken(id)
	if not saved.is_empty():
		return _upgraded(saved, id, "救回来的")
	return {}


func _upgraded(data: Dictionary, id: String, which: String) -> Dictionary:
	var up: Variant = _upgrade(data)
	if up is Dictionary and _valid(up):
		return up
	CrashTrail.note("存档：char_%s %s读得出来，整理（升级）时出错" % [id, which])
	return {}


func _rescue_broken(id: String) -> Dictionary:
	var path := "user://char_%s.json" % id
	var best := {}
	var from := ""
	for p: String in [path + ".tmp", path, path + ".bak"]:
		if not FileAccess.file_exists(p):
			continue
		var d := _read_json(p)
		if _valid(d) and (best.is_empty() or float(d.get("play_time", 0.0)) > float(best.get("play_time", 0.0))):
			best = d
			from = p
	if best.is_empty():
		return {}
	DirAccess.make_dir_recursive_absolute("user://broken")
	var stamp := int(Time.get_unix_time_from_system())
	for ext in ["", ".bak", ".tmp"]:
		if FileAccess.file_exists(path + ext):
			copy_file(path + ext, "user://broken/%d_char_%s.json%s" % [stamp, id, ext])
	_write_json(path, best)
	CrashTrail.note("存档急救：char_%s 从 %s 救回来了" % [id, from.get_file()])
	recovered.emit(String(best.get("name", id)))
	return best


func name_taken(char_name: String) -> bool:
	for c in list_characters():
		if c.name == char_name:
			return true
	return false


func new_character(char_name: String, char_class := ClassDefs.DEFAULT) -> Dictionary:
	var c := make_character(char_name, char_class)
	_write_json("user://char_%s.json" % c.id, c)
	_index(String(c.id), true)
	_write_json("user://profile.json", profile)
	return c


func make_character(char_name: String, char_class := ClassDefs.DEFAULT, temp := false) -> Dictionary:
	var progress := {"0": {waypoints = ["town"], quests = {}, boss_kills = [], cleared = []}}
	var c := {
		"id": "%d%03d" % [int(Time.get_unix_time_from_system()), randi() % 1000],
		"name": char_name, "class": char_class, "save_version": SAVE_VERSION,
		"created": Time.get_unix_time_from_system(), "play_time": 0.0,

		"level": 1, "exp": 0, "skill_points": 1, "skills": {}, "skill_slots": SkillSlots.default_slots(char_class), "skill_auto": [SkillDefs.basic_id(char_class)],
		"gold": 0, "potions": 3,
		"intro_done": false,

		"tier": 0, "tier_open": 0, "tier_clears": [], "bonus_maps": [], "act": 1,

		"boss_power": {}, "power_free": 0.0, "power_recent": [], "abyss_fail": -1, "abyss_chances": 0, "abyss_restart": true,
		"progress": progress,
		"stats": {"kills": 0, "deaths": 0},
		"inventory": Items.starter_inventory(char_class),
	}
	if temp:
		c.temp = true
	return c


func select(c: Dictionary) -> void:
	session.close()
	session = CharacterSession.new(c, profile, mark_dirty, save_current, list_characters, options)
	_dirty = false
	profile.last_char = c.id
	_write_json("user://profile.json", profile)
	_since_save = 0.0


func deselect() -> void:
	save_current()
	session.close()
	session = CharacterSession.new({}, profile, Callable(), Callable(), list_characters, options)
	_dirty = false


func delete_character(id: String) -> void:
	DirAccess.make_dir_recursive_absolute("user://deleted")
	var stamp := int(Time.get_unix_time_from_system())
	for ext in [".json", ".json.bak", ".json.tmp"]:
		var from := "user://char_%s%s" % [id, ext]
		if FileAccess.file_exists(from):
			var to := "user://deleted/%d_char_%s%s" % [stamp, id, ext]
			if move_file(from, to) != OK and copy_file(from, to) == OK:
				DirAccess.remove_absolute(from)
	_index(id, false)
	if profile.get("last_char") == id:
		profile.last_char = ""
	_write_json("user://profile.json", profile)


func _index(id: String, on: bool) -> void:
	var ids: Array = profile.get_or_add("char_ids", [])
	if on and not id in ids:
		ids.append(id)
	elif not on:
		ids.erase(id)


func mark_dirty() -> void:
	_dirty = true


func save_current() -> void:
	if current.is_empty() or current.get("temp", false):
		return
	session.saving.emit()
	Items.write_back(session)
	_index(String(current.id), true)
	_write_json("user://char_%s.json" % current.id, current)
	_write_json("user://profile.json", profile)
	_check_written("user://char_%s.json" % current.id)
	_dirty = false
	_since_save = 0.0


func save_profile() -> void:
	if not current.is_empty() and not current.get("temp", false):
		save_current()
		return
	_write_json("user://profile.json", profile)


func floor_flooded(id: StringName) -> bool:
	return session.floor_flooded(id)


func tier() -> int:
	return session.tier()


func tier_open() -> int:
	return session.tier_open()


func level_open_abyss() -> bool:
	return session.level_open_abyss()


func tier_name(t := -1) -> String:
	return session.tier_name(t)


func abyss_best() -> int:
	return session.abyss_best()


func note_abyss(lay: int) -> void:
	session.note_abyss(lay)


func boss_power(kind: StringName) -> int:
	return session.boss_power(kind)


func alloc_power(kind: StringName, n: int) -> int:
	return session.alloc_power(kind, n)


func reset_power() -> int:
	return session.reset_power()


func power_free() -> int:
	return session.power_free()


func power_free_exact() -> float:
	return session.power_free_exact()


func add_power(x: float) -> void:
	session.add_power(x)


func power_spent() -> int:
	return session.power_spent()


func power_total() -> int:
	return session.power_total()


func power_recent_count(kind: StringName) -> int:
	return session.power_recent_count(kind)


func power_variety(kind: StringName) -> float:
	return session.power_variety(kind)


func note_power_kill(kind: StringName) -> void:
	session.note_power_kill(kind)


func power_mods() -> Dictionary:
	return session.power_mods()


func abyss_challenge(lay: int) -> bool:
	return session.abyss_challenge(lay)


func abyss_fail() -> int:
	return session.abyss_fail()


func abyss_chances() -> int:
	return session.abyss_chances()


func abyss_records() -> Dictionary:
	return session.abyss_records()


func tier_cleared(t: int) -> bool:
	return session.tier_cleared(t)


func is_bonus(region: StringName) -> bool:
	return session.is_bonus(region)


func progress() -> Dictionary:
	return session.progress()


func waypoint_active(region: StringName) -> bool:
	return session.waypoint_active(region)


func map_cleared(region: StringName) -> bool:
	return session.map_cleared(region)


func mark_cleared(region: StringName) -> void:
	session.mark_cleared(region)


func activate_waypoint(region: StringName) -> bool:
	return session.activate_waypoint(region)


func _valid(data: Dictionary) -> bool:
	for k in REQUIRED:
		if not data.has(k):
			return false
	return true


func _upgrade(data: Dictionary) -> Dictionary:
	var v := int(data.save_version)
	while v < SAVE_VERSION:
		v += 1
		if v == 2:
			_upgrade_skills(data)
		elif v == 3:
			_upgrade_tiers(data)
		elif v == 4:
			_upgrade_cleared(data)
		elif v == 5:
			_upgrade_abyss(data)
	data.save_version = SAVE_VERSION
	_fix_tier_open(data)
	_fix_boss_power(data)
	return data


static func _fix_boss_power(data: Dictionary) -> void:
	if not data.has("abyss_power"):
		return
	var p := int(data.abyss_power)
	data.erase("abyss_power")
	if p > 0 and (data.get("boss_power", {}) as Dictionary).is_empty():
		data.boss_power = {"dark_god": p, "tide_lord": p}


static func _fix_tier_open(data: Dictionary) -> void:
	if not data.has("tier_open"):
		return
	var open_t := int(data.tier_open)
	for t in data.get("tier_clears", []):
		if int(t) >= 1 and int(t) < Tiers.ABYSS:
			open_t = maxi(open_t, int(t) + 1)
	data.tier_open = mini(open_t, Tiers.ABYSS + Tiers.ABYSS_MAX)
	if int(data.get("tier", 0)) > Tiers.ABYSS + Tiers.ABYSS_MAX:
		data.tier = Tiers.ABYSS + Tiers.ABYSS_MAX
	if not data.get("abyss_restart", false):
		data.abyss_restart = true
		if open_t > Tiers.ABYSS + RESTART_LAYER:
			data.tier_open = Tiers.ABYSS + RESTART_LAYER
			if int(data.get("tier", 0)) >= Tiers.ABYSS:
				data.tier = Tiers.ABYSS + RESTART_LAYER
			data.abyss_fail = -1
			data.abyss_chances = 0
			data.abyss_restart_note = true


const RESTART_LAYER := 1


const OLD_TIER_LAYER := {4: 2, 5: 3, 6: 5, 7: 7, 8: 8, 9: 10}
static func _upgrade_abyss(data: Dictionary) -> void:
	var to_new := func(t: int) -> int: return Tiers.ABYSS + int(OLD_TIER_LAYER[t]) if OLD_TIER_LAYER.has(t) else t
	data.tier = to_new.call(int(data.get("tier", 0)))
	data.tier_open = to_new.call(int(data.get("tier_open", 0)))
	var clears: Array = []
	var k := 0
	for t in data.get("tier_clears", []):
		if int(t) <= 3:
			clears.append(int(t))
		elif k < Tiers.ABYSS_MILESTONES.size():
			clears.append(Tiers.MILESTONE_KEY + int(Tiers.ABYSS_MILESTONES[k]))
			k += 1
	data.tier_clears = clears


static func _upgrade_tiers(data: Dictionary) -> void:
	var map := [0, 1, 4]
	var open_t: int = map[clampi(int(data.get("unlocked_difficulty", 0)), 0, 2)]
	data.tier_open = open_t
	data.tier = mini(map[clampi(int(data.get("difficulty", 0)), 0, 2)], open_t)
	data.tier_clears = []
	data.bonus_maps = []
	var prog: Dictionary = data.get("progress", {})
	var story: Dictionary = prog.get("0", {waypoints = ["town"], quests = {}, boss_kills = []})
	data.progress = {"0": story}
	data.erase("difficulty")
	data.erase("unlocked_difficulty")


static func _upgrade_cleared(data: Dictionary) -> void:
	var story: Dictionary = (data.get("progress", {}) as Dictionary).get("0", {})
	var wp: Array = story.get_or_add("waypoints", ["town"])
	var kills: Array = story.get("boss_kills", [])
	var cleared: Array = story.get_or_add("cleared", [])
	for a in RegionDefs.ACTS.size():
		var order: Array = RegionDefs.ACTS[a].order
		var last := -1
		for i in order.size():
			if String(order[i]) in wp:
				last = i
		if a + 1 < RegionDefs.ACTS.size() and String(RegionDefs.ACTS[a + 1].town) in wp:
			last = order.size()
		for i in order.size():
			var id := String(order[i])
			if RegionDefs.is_town(order[i]):
				continue
			var boss := String(RegionDefs.get_def(order[i]).get("boss", ""))
			if i >= last and (boss == "" or not boss in kills):
				continue
			if not id in cleared:
				cleared.append(id)
			if not id in wp:
				wp.append(id)


static func _upgrade_skills(data: Dictionary) -> void:
	var old: Dictionary = data.get("skills", {})
	var sk := {}
	for k in old:
		var key := String(k)
		if key.is_valid_int() and int(key) >= 0 and int(key) < BerserkerSkills.OLD_IDS.size():
			key = BerserkerSkills.OLD_IDS[int(key)]
		sk[key] = int(old[k])
	data.skills = sk
	var slots := [BerserkerSkills.ATTACK]
	var old_slots: Array = data.get("skill_slots", [])
	for i in 5:
		var k := int(old_slots[i]) if i < old_slots.size() else -1
		slots.append(BerserkerSkills.OLD_IDS[k] if k >= 0 and k < BerserkerSkills.OLD_IDS.size() else "")
	data.skill_slots = slots
	var auto := [BerserkerSkills.ATTACK]
	for k in data.get("skill_auto", []):
		if int(k) >= 0 and int(k) < BerserkerSkills.OLD_IDS.size():
			auto.append(BerserkerSkills.OLD_IDS[int(k)])
	data.skill_auto = auto


func _read_json(path: String) -> Dictionary:
	return preload("res://framework/persistence/json_file.gd").read_dictionary(path)


func _write_json(path: String, data: Dictionary) -> void:
	var tmp := path + ".tmp"
	if not _write_local(tmp, data):
		push_error("存档写入失败：%s" % path)
		return
	if FileAccess.file_exists(path):
		if FileAccess.file_exists(path + ".bak"):
			DirAccess.remove_absolute(path + ".bak")
		if _rename(path, path + ".bak") != OK or not FileAccess.file_exists(path + ".bak"):
			copy_file(path, path + ".bak")

	if _rename(tmp, path) != OK or FileAccess.file_exists(tmp):
		var ok := copy_file(tmp, path) == OK
		if ok:
			DirAccess.remove_absolute(tmp)
		if not ok:
			CrashTrail.note("存档：%s 写不进去（换名、复制都失败）" % path.get_file())
			push_error("存档换名失败：%s" % path)
		if not _said_copy or not ok:
			_said_copy = true
			print("[存档] %s 换名失败，改用复制：%s" % [path.get_file(), "成功" if ok else "也失败了"])
			CrashTrail.note("存档：%s 换名失败，改用复制（%s）" % [path.get_file(), "成功" if ok else "也失败"])


func _check_written(path: String) -> void:
	var there := FileAccess.file_exists(path)
	if there and _said_saved:
		return
	_said_saved = true
	var line := "存档：%s %s" % [path.get_file(), "存好了（%d 字节）" % FileAccess.get_file_as_bytes(path).size() if there else "存完却找不到！"]
	print("[存档] ", line)
	CrashTrail.note(line)


func _purge_deleted() -> void:
	var dir := "user://deleted"
	if not DirAccess.dir_exists_absolute(dir):
		return
	var limit := Time.get_unix_time_from_system() - DELETED_KEEP_DAYS * 86400
	for f in DirAccess.get_files_at(dir):
		if int(f.get_slice("_", 0)) < limit:
			DirAccess.remove_absolute(dir + "/" + f)

func _write_local(path: String, data: Dictionary) -> bool:
	return preload("res://framework/persistence/json_file.gd").write_dictionary(path, data) == OK
