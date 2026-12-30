class_name FireStripes
extends Node2D


var rects: Array[Rect2] = []
var delay := 0.0
var warn := 1.0
var burn := 0.45
var damage_ratio := 0.12
var level := 1

var _t := 0.0
var _hit := false


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	_t += delta
	var u := _t - delay
	if u >= warn + burn:
		queue_free()
		return
	if u >= warn and not _hit:
		_hit = true
		SceneFeedback.of(self).play(&"fire_burst", -2.0, 0.1)
		SceneFeedback.of(self).shake(0.3)
		for p: Actor in Combat.of(self).friends():
			for r in rects:
				if r.grow(p.radius).has_point(p.global_position):
					Combat.of(self).hurt_friend(p, damage_ratio, level, p.global_position, false, &"fire")
					Poison.apply(p, damage_ratio * 0.1, 3.0, level, Poison.FIRE)
					break
	queue_redraw()


func _draw() -> void:
	var u := _t - delay
	if u < 0.0:
		return
	if u < warn:
		var k := u / warn
		for r in rects:
			draw_rect(r, Color(0.9, 0.12, 0.06, 0.12 + 0.22 * k))
			draw_rect(r, Color(1.0, 0.3, 0.15, 0.85), false, 1.0)
	else:
		var a := 1.0 - (u - warn) / burn
		for r in rects:
			draw_rect(r, Color(1.0, 0.55, 0.12, 0.75 * a))
			draw_rect(r.grow(-6.0), Color(1.0, 0.92, 0.55, 0.8 * a))
