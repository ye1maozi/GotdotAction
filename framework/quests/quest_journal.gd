extends RefCounted

const Objectives = preload("res://framework/quests/objective_rules.gd")

signal changed(kind: StringName, key: String, value: Variant)

var _progress: Dictionary
var states: Dictionary
var _claiming := {}
var _enabled: bool


func _init(progress: Dictionary, enabled := true) -> void:
	_progress = progress
	_enabled = enabled
	states = progress.get_or_add("quests", {})


func close() -> void:
	_enabled = false


func state(id: StringName) -> String:
	return String(states.get(String(id), ""))


func set_state(id: StringName, value: String) -> bool:
	if not _enabled or id == &"" or value == state(id):
		return false
	states[String(id)] = value
	changed.emit(&"state", String(id), value)
	return true


func items() -> Dictionary:
	return states.get_or_add("items", {})


func flags() -> Dictionary:
	return states.get_or_add("flags", {})


func add_item(key: String, amount := 1) -> void:
	if not _enabled or amount == 0:
		return
	var bag := items()
	var total := int(bag.get(key, 0)) + amount
	bag[key] = total
	changed.emit(&"item", key, total)


func set_flag(key: String) -> void:
	if not _enabled or flags().get(key, false):
		return
	flags()[key] = true
	changed.emit(&"flag", key, true)


func collect(key: String, token: Variant, storage: Variant = null) -> bool:
	if not _enabled or not Objectives.collect_once(items() if storage == null else storage, key, token):
		return false
	changed.emit(&"collect", key, token)
	return true


func boss_killed(id: StringName) -> bool:
	return String(id) in _progress.get("boss_kills", [])


func record_boss(id: StringName) -> bool:
	if not _enabled or id == &"" or not Objectives.collect_once(_progress, "boss_kills", String(id)):
		return false
	changed.emit(&"boss", String(id), true)
	return true


# The caller validates objectives. A rejected grant must leave rewards untouched.
func complete(id: StringName, grant: Callable) -> bool:
	if not _enabled or id == &"" or _claiming.has(id) or state(id) == "done":
		return false
	_claiming[id] = true
	var accepted := bool(grant.call(id))
	if accepted:
		set_state(id, "done")
	_claiming.erase(id)
	return accepted
