class_name WaterJet
extends Node2D


signal ended(at: Vector2)

const GROW := 0.18

var dir := Vector2.RIGHT
var length := 320.0
var width := 32.0
var delay := 1.0
var hold := 1.1
var damage_ratio := 0.1
var knock := 64.0
var slow: Array = [0.35, 1.5]
var level := 1

var _t := 0.0
var _hit := false
var _hits := {}
var _splash_t := 0.0
var _flowing := false


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	_t += delta
	if _t < delay:
		return
	if not _flowing:
		_flowing = true
		SceneFeedback.of(self).play(&"water_jet", -4.0)
	var u := _t - delay
	if u >= hold:
		ended.emit(global_position + dir * length)
		queue_free()
		return
	var head := length * minf(u / GROW, 1.0)
	for p: Actor in Combat.of(self).friends():
		if _hits.has(p):
			continue
		var d := p.global_position - global_position
		var along := d.dot(dir)
		if along >= 0.0 and along <= head and absf(d.dot(dir.orthogonal())) <= width * 0.5 + p.radius:
			_hits[p] = true
			_hit = true
			Combat.of(self).hurt_friend(p, damage_ratio, level, p.global_position - dir * 12.0, false, &"cold")
			if slow.size() == 2:
				p.apply_slow(float(slow[0]), float(slow[1]))
			p.knockback(dir, knock)
	_splash_t -= delta
	if _splash_t <= 0.0:
		_splash_t = 0.12
		FxLib.bubbles(SceneFeedback.of(self), global_position + dir * head, 3, 6.0)
	queue_redraw()


func _draw() -> void:
	if _t < delay:
		return
	var u := _t - delay
	var head := length * minf(u / GROW, 1.0)
	var fade := clampf((hold - u) / 0.2, 0.0, 1.0)
	var side := dir.orthogonal()
	var half := width * 0.5 * (0.7 + 0.3 * fade)
	var quad := PackedVector2Array([side * half, side * - half, dir * head + side * - half, dir * head + side * half])
	draw_colored_polygon(quad, Color(0.2, 0.46, 0.58, 0.72 * fade))
	var inner := PackedVector2Array([side * half * 0.55, side * half * -0.55, dir * head + side * half * -0.55, dir * head + side * half * 0.55])
	draw_colored_polygon(inner, Color(0.42, 0.72, 0.82, 0.6 * fade))

	var foam := Color(0.92, 1.0, 1.0, 0.9 * fade)
	for i in 14:
		var along := fposmod(u * 420.0 + float(i) * 37.0, maxf(head, 1.0))
		var off := sin(float(i) * 2.1) * half * 0.85
		var at := (dir * along + side * off).round()
		draw_line(at, (at + dir * 6.0).round(), foam, 1.0)
	draw_line((side * half).round(), (dir * head + side * half).round(), Color(0.8, 0.95, 1.0, 0.8 * fade), 1.0)
	draw_line((side * - half).round(), (dir * head + side * - half).round(), Color(0.8, 0.95, 1.0, 0.8 * fade), 1.0)
