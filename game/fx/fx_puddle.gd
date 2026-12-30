class_name FxPuddle
extends Node2D


var radius := 12.0
var life := 2.5

var _t := 0.0


func _process(delta: float) -> void:
	_t += delta
	if _t >= life:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var k := 1.0 - _t / life
	var r := radius * (0.5 + 0.5 * k)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.5))
	draw_circle(Vector2.ZERO, r, Color(0.14, 0.28, 0.34, 0.6 * k))
	draw_arc(Vector2.ZERO, r, 0.0, TAU, 20, Color(0.5, 0.75, 0.8, 0.5 * k), 1.0)
	draw_set_transform(Vector2.ZERO)
