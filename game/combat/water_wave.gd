class_name WaterWave
extends Node2D


const BAND := 8.0

var r0 := 64.0
var r1 := 192.0
var speed := 128.0
var damage_ratio := 0.08
var slow: Array = [0.35, 1.5]
var level := 1
var fire := false

var _r := 0.0
var _hit := false
var _hits := {}


func _ready() -> void:
	_r = r0
	SceneFeedback.of(self).play(&"water_wave", -2.0)


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	var last := _r
	_r += speed * delta
	if _r >= r1:
		queue_free()
		return
	for p: Actor in Combat.of(self).friends():
		if _hits.has(p):
			continue
		var d := p.global_position.distance_to(global_position)
		if d >= last - BAND - p.radius and d <= _r + p.radius:
			_hits[p] = true
			_hit = true
			Combat.of(self).hurt_friend(p, damage_ratio, level, global_position, false, &"fire" if fire else &"cold")
			if slow.size() == 2:
				p.apply_slow(float(slow[0]), float(slow[1]))
			if fire:
				Poison.apply(p, damage_ratio * 0.1, 3.0, level, Poison.FIRE)
			p.knockback(p.global_position - global_position, 10.0)
	queue_redraw()


func _draw() -> void:
	var u := (_r - r0) / maxf(r1 - r0, 1.0)
	var a := 0.9 * (1.0 - u * u)
	var points := maxi(int(_r / 2.5), 32)
	var c0 := Color(1.0, 0.85, 0.45, a) if fire else Color(0.82, 0.96, 1.0, a)
	var c1 := Color(0.95, 0.4, 0.1, a * 0.8) if fire else Color(0.32, 0.62, 0.74, a * 0.8)
	var c2 := Color(0.5, 0.14, 0.04, a * 0.45) if fire else Color(0.2, 0.42, 0.52, a * 0.45)
	draw_arc(Vector2.ZERO, _r, 0.0, TAU, points, c0, 2.0)
	draw_arc(Vector2.ZERO, _r - 3.0, 0.0, TAU, points, c1, 3.0)
	draw_arc(Vector2.ZERO, _r - 7.0, 0.0, TAU, points, c2, 2.0)
	var foam := Color(1.0, 0.95, 0.7, a) if fire else Color(0.95, 1.0, 1.0, a)
	for i in 28:
		var ang := TAU * i / 28.0 + sin(float(i) * 2.3) * 0.1
		var off := sin(_r * 0.3 + float(i)) * 2.0
		draw_rect(Rect2((Vector2.from_angle(ang) * (_r + off)).round(), Vector2(2, 1)), foam)
