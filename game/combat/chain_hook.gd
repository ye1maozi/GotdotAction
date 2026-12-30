class_name ChainHook
extends Node2D


const STOP := 40.0
const HIT := 10.0
const BACK_SPEED := 1.4

var owner_m: Monster
var dir := Vector2.RIGHT
var length := 256.0
var speed := 512.0
var damage_ratio := 0.1
var caught := false

var _r := 0.0
var _back := false


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	if not is_instance_valid(owner_m) or owner_m.dead:
		queue_free()
		return
	global_position = owner_m.global_position
	var p := Combat.of(self).player
	if _back:
		_r -= speed * BACK_SPEED * delta
		if caught and p != null:
			_r = minf(_r, p.global_position.distance_to(global_position))
		if _r <= STOP * 0.5:
			queue_free()
			return
	else:
		_r += speed * delta
		var tip := global_position + dir * _r
		var combat := Combat.of(self)
		if combat.streamed_map != null and not combat.streamed_map.clear_segment(global_position, tip, false, true):
			_back = true
		elif p != null and not p.dead and combat.allows_hostile_hit(global_position, p.global_position) and tip.distance_to(p.global_position) <= HIT + p.radius:
			_catch(p)
		elif _r >= length or combat.blocks_shot(tip):
			_back = true
	queue_redraw()


func _catch(p: Actor) -> void:
	caught = true
	_back = true
	owner_m.hit_player(p, damage_ratio)
	var to := global_position - p.global_position
	p.knockback(to, maxf(to.length() - STOP, 0.0))
	p.apply_slow(0.7, 0.5)
	SceneFeedback.of(self).play(&"hook_hit", -2.0)
	FxLib.sparks(SceneFeedback.of(self), p.center(), - dir, 6)
	SceneFeedback.of(self).shake(0.3)


func _draw() -> void:
	if not is_instance_valid(owner_m):
		return
	var from := owner_m.hand_pos() - global_position
	var tip := dir * _r + Vector2(0, -12)
	var n := maxi(int(from.distance_to(tip) / 5.0), 1)
	for i in n + 1:
		var at := from.lerp(tip, float(i) / n).round()
		var c := Color(0.62, 0.5, 0.36) if i % 2 == 0 else Color(0.3, 0.22, 0.16)
		draw_rect(Rect2(at - Vector2.ONE, Vector2(3, 2) if i % 2 == 0 else Vector2(2, 3)), c)

	var side := dir.orthogonal()
	var base := tip.round()
	draw_line(base, (base + dir * 8.0).round(), Color(0.7, 0.72, 0.76), 2.0)
	draw_line((base + dir * 8.0).round(), (base + dir * 5.0 + side * 7.0).round(), Color(0.7, 0.72, 0.76), 2.0)
	draw_line((base + dir * 5.0 + side * 7.0).round(), (base - dir + side * 6.0).round(), Color(0.92, 0.94, 0.96), 1.0)
	draw_rect(Rect2(Vector2(_r * dir.x, _r * dir.y).round() + Vector2(-2, 0), Vector2(4, 1)), Color(0, 0, 0, 0.35))
