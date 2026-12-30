class_name QuestItem
extends Node2D


const PICK := 30.0
const COLOR := Color(1.0, 0.5, 1.0)
const FLY_DELAY := 0.5
const FLY_ACCEL := 900.0
const FLY_MAX := 520.0

var kind := ""
var fly_to: Node2D
var _t := 0.0
var _speed := 0.0
var _tex: Texture2D
var _glow: SoftGlow


var _chain: Dictionary


func _init(k: String, chain: Dictionary = {}) -> void:
	_chain = chain
	kind = k
	var icon := String(QuestDefs.ITEMS.get(k, {}).get("icon", k))
	if k == "relic":
		icon = String(_chain.get("icon", icon))
	_tex = load("res://assets/icons/items/quest_%s.png" % icon)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_glow = SoftGlow.new()
	_glow.color = COLOR
	_glow.radius = 16.0
	_glow.show_behind_parent = true
	add_child(_glow)
	add_to_group(&"quest_targets")
	add_to_group(&"quest_loot")


func title() -> String:
	if kind == "relic":
		var pieces: Array = _chain.get("pieces", [])
		var i := int(get_meta(&"relic", -1))
		if i >= 0 and i < pieces.size():
			return String(pieces[i].get("name", ""))
		return String(_chain.get("item", "任务物品"))
	var n := String(QuestDefs.ITEMS.get(kind, {}).get("name", ""))
	return n if n != "" else "任务物品"


func flying() -> bool:
	return fly_to != null and _t >= FLY_DELAY


func _process(delta: float) -> void:
	_t += delta
	if fly_to != null and not is_instance_valid(fly_to):
		fly_to = null
	if flying():
		_speed = minf(_speed + FLY_ACCEL * delta, FLY_MAX)
		var nav := Combat.of(self).streamed_map
		if nav == null or nav.level_at(global_position) == nav.level_at(fly_to.global_position):
			global_position = global_position.move_toward(fly_to.global_position, _speed * delta)
	queue_redraw()


func _draw() -> void:
	var lift := roundf(sin(_t * 3.0) * 2.0) - 6.0
	if not flying():
		draw_circle(Vector2.ZERO, 7.0, Color(0, 0, 0, 0.35))
	var glow := 0.35 + 0.15 * sin(_t * 4.0)
	_glow.position = Vector2(0, lift - 8.0)
	_glow.strength = glow * (2.2 if flying() else 1.5)
	_glow.queue_redraw()
	draw_texture(_tex, Vector2(-8, lift - 16.0))
