class_name BellWave
extends Node2D


const WIDTH := 14.0

var speed := 150.0
var max_r := 300.0
var damage_ratio := 0.1
var level := 1
var elem: StringName = &"cold"

var _r := 8.0
var _hits := {}


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	_r += speed * delta
	if _r >= max_r:
		queue_free()
		return
	for p: Actor in Combat.of(self).friends():
		if _hits.has(p) or p.dead or absf(p.global_position.distance_to(global_position) - _r) > WIDTH:
			continue
		_hits[p] = true
		Combat.of(self).hurt_friend(p, damage_ratio, level, global_position, false, elem)
		p.knockback(p.global_position - global_position, 10.0)
		FxLib.glow(SceneFeedback.of(self), p.global_position + Vector2(0, -10), 9.0, Color(0.7, 0.92, 1.0))
	queue_redraw()


func _draw() -> void:
	var a := 1.0 - _r / max_r
	draw_arc(Vector2.ZERO, _r, 0.0, TAU, 72, Color(0.45, 0.75, 0.9, 0.5 * a), WIDTH)
	draw_arc(Vector2.ZERO, _r, 0.0, TAU, 72, Color(0.9, 0.97, 1.0, 0.9 * a), 2.0)
	draw_arc(Vector2.ZERO, _r - 6.0, 0.0, TAU, 72, Color(0.75, 0.9, 1.0, 0.4 * a), 1.0)
