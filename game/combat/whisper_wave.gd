class_name WhisperWave
extends Node2D


const WIDTH := 22.0
const MOVING := 30.0

var speed := 180.0
var max_r := 560.0
var damage_ratio := 0.1
var level := 1

var _r := 12.0
var _hit := false
var _hits := {}


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	_r += speed * delta
	if _r >= max_r:
		queue_free()
		return
	for p: Actor in Combat.of(self).friends():
		if _hits.has(p) or absf(p.global_position.distance_to(global_position) - _r) > WIDTH:
			continue
		_hits[p] = true
		_hit = true
		if p.velocity.length() < MOVING:
			Combat.of(self).hurt_friend(p, damage_ratio, level, global_position, false, &"light")
			FxLib.void_puff(SceneFeedback.of(self), p.global_position + Vector2(0, -12), 10)
	queue_redraw()


func _draw() -> void:
	var a := 1.0 - _r / max_r
	draw_arc(Vector2.ZERO, _r, 0.0, TAU, 96, Color(0.55, 0.42, 1.0, 0.8 * a), WIDTH * 0.6)
	draw_arc(Vector2.ZERO, _r, 0.0, TAU, 96, Color(0.92, 0.88, 1.0, 0.9 * a), 3.0)
