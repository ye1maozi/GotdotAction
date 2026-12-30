class_name BonePile
extends Node2D


const LIFE := 30.0

var corpse_life := 30.0
var lasting := false
var _left := LIFE
var _bits: Array = []


func _ready() -> void:
	for i in 14:
		var a := randf() * TAU
		var r := sqrt(randf()) * 8.0
		_bits.append([Vector2(cos(a) * r, sin(a) * r * 0.45).round(), Vector2(2, 1) if i % 2 == 0 else Vector2.ONE,
			Color(0.82, 0.86, 0.76) if i % 3 else Color(0.55, 0.62, 0.52)])
	Combat.of(self).add_remains(self)
	if lasting:
		set_process(false)
	queue_redraw()


func has_corpse() -> bool:
	return _left > 0.0 and not is_queued_for_deletion()


func consume_corpse() -> void:
	_left = 0.0
	queue_free()


func _process(delta: float) -> void:
	_left -= delta
	if _left <= 0.0:
		queue_free()
		return
	visible = _left > 1.0 or int(_left * 8.0) % 2 == 0


func _draw() -> void:
	for b in _bits:
		draw_rect(Rect2(b[0], b[1]), b[2])
