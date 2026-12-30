class_name DelayedBlast
extends Node2D


var radius := 44.0
var delay := 0.7
var damage_ratio := 0.1
var level := 1
var style := "blast"
var once := {}
var elem: StringName = &""
var _t := 0.0


func base_elem() -> StringName:
	return &"fire" if style == "fire" else elem


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	_t += delta
	queue_redraw()
	if _t < delay:
		return
	if style == "spike":
		FxLib.bone_spikes(SceneFeedback.of(self), global_position, radius)
	elif style == "geyser":
		FxLib.splash(SceneFeedback.of(self), global_position, 1.8)
		FxLib.splash(SceneFeedback.of(self), global_position + Vector2(0, -10), 1.2)
		FxLib.glow(SceneFeedback.of(self), global_position, radius, Color(0.6, 0.9, 1.0), true)
	elif style == "fire":
		FxLib.ember_puff(SceneFeedback.of(self), global_position, 10)
		FxLib.glow(SceneFeedback.of(self), global_position, radius, Color(1.0, 0.55, 0.2), true)
		SceneFeedback.of(self).play(&"fire_burst", -8.0, 0.15)
		var pool := BloodPool.new()
		pool.fire = true
		pool.level = level
		pool.radius = radius * 0.8
		pool.duration = 2.5
		pool.damage_ratio = damage_ratio * 0.2
		Combat.of(self).add_ground(pool, global_position)
	else:
		FxLib.corpse_explode(SceneFeedback.of(self), global_position, radius)
	for p: Actor in Combat.of(self).friends():
		if once.has(p) or p.global_position.distance_to(global_position) > radius + p.radius:
			continue
		once[p] = true
		Combat.of(self).hurt_friend(p, damage_ratio, level, global_position, false, base_elem())
		p.knockback(p.global_position - global_position, 24.0)
	queue_free()


func _draw() -> void:
	var u := clampf(_t / delay, 0.0, 1.0)
	draw_circle(Vector2.ZERO, radius * u, Color(0.9, 0.15, 0.1, 0.22))
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 40, Color(1.0, 0.25, 0.2, 0.85), 1.0)
