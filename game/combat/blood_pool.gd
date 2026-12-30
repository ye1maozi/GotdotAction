class_name BloodPool
extends Node2D


const TICK := 0.5

const SALT_SLOW := 0.5
var radius := 38.0
var duration := 3.0
var damage_ratio := 0.02
var heal_ratio := 0.05
var level := 1
var poison := false
var fire := false
var shock := false
var salt := false
var elem: StringName = &""


func base_elem() -> StringName:
	return &"fire" if fire else &"light" if shock else &"poison" if poison else elem

var _t := 0.0
var _tick := 0.0
var _bubbles: Array = []


func _ready() -> void:
	if poison or fire or shock or salt:
		heal_ratio = 0.0
	SceneFeedback.of(self).play(&"spark_crack" if shock else &"bubble" if salt else &"blood_pool", -3.0)
	for i in 7:
		var a := randf() * TAU
		var r := sqrt(randf()) * radius * 0.8
		_bubbles.append([Vector2(cos(a) * r, sin(a) * r).round(), randf() * TAU])


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	_t += delta
	if _t >= duration:
		queue_free()
		return
	_tick -= delta
	if _tick <= 0.0:
		_tick = TICK
		for p: Actor in Combat.of(self).friends():
			if p.global_position.distance_to(global_position) > radius + p.radius * 0.5:
				continue
			if salt:
				p.apply_slow(SALT_SLOW, TICK + 0.1)
				continue
			Combat.of(self).hurt_friend(p, damage_ratio, level, global_position, false, base_elem())
			if shock:
				p.apply_slow(0.45, 0.7)
		for e in Combat.of(self).enemies():
			var m := e as Monster
			if m != null and m.global_position.distance_to(global_position) <= radius and m.life < m.max_life:
				m.heal(m.max_life * heal_ratio * TICK)
				FxLib.glow(SceneFeedback.of(self), m.center(), 8.0, Color(1.0, 0.3, 0.3))
	queue_redraw()


func _draw() -> void:
	if duration - _t < 0.5 and int(_t * 16.0) % 2 == 0:
		return
	var grow := minf(_t / 0.15, 1.0)
	var r := radius * grow
	var c0 := Color(0.12, 0.3, 0.05, 0.5) if poison else Color(0.35, 0.02, 0.05, 0.55)
	var c1 := Color(0.2, 0.45, 0.08, 0.45) if poison else Color(0.5, 0.04, 0.08, 0.5)
	var c2 := Color(0.5, 0.85, 0.2, 0.8) if poison else Color(0.8, 0.12, 0.15, 0.8)
	var cb := Color(0.7, 1.0, 0.4) if poison else Color(0.9, 0.3, 0.3)
	if shock:
		c0 = Color(0.12, 0.06, 0.32, 0.55)
		c1 = Color(0.3, 0.2, 0.62, 0.5)
		c2 = Color(0.72, 0.6, 1.0, 0.85)
		cb = Color(0.95, 0.92, 1.0)
	if salt:
		c0 = Color(0.55, 0.56, 0.52, 0.45)
		c1 = Color(0.72, 0.73, 0.68, 0.45)
		c2 = Color(0.86, 0.87, 0.82, 0.8)
		cb = Color(0.96, 0.97, 0.93)
	if fire:
		c0 = Color(0.3, 0.08, 0.02, 0.55)
		c1 = Color(0.65, 0.2, 0.04, 0.5)
		c2 = Color(1.0, 0.5, 0.12, 0.85)
		cb = Color(1.0, 0.8, 0.3)
	draw_circle(Vector2.ZERO, r, c0)
	draw_circle(Vector2.ZERO, r * 0.7, c1)
	draw_arc(Vector2.ZERO, r, 0.0, TAU, 40, c2, 1.0)
	for b in _bubbles:
		var s := sin(_t * 5.0 + float(b[1]))
		if s > 0.3:
			var pos: Vector2 = b[0] * grow
			draw_rect(Rect2(pos.round(), Vector2(2, 1) if s > 0.8 else Vector2.ONE), cb)
