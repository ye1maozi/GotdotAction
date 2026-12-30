class_name FireSeed
extends Node2D


var _t := randf() * 10.0
var life := 30.0
var big := false


func _ready() -> void:
	LightSource.attach(self, Color(1.0, 0.6, 0.25), 72.0 if big else 48.0, 0.85 if big else 0.7, 0.2, Vector2(0, -4))


func _process(delta: float) -> void:
	_t += delta
	life -= delta
	if life <= 0.0:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var k := 2.0 if big else 1.0
	var h := (3.0 + floorf(2.0 * (0.5 + 0.5 * sin(_t * 9.0)))) * k
	draw_rect(Rect2(-2 * k, -2, 4 * k, 2), Color(0.55, 0.15, 0.05))
	draw_rect(Rect2(-1.5 * k, -2 - h, 3 * k, h), Color(0.95, 0.4, 0.1))
	draw_rect(Rect2(-0.5 * k, -1 - h * 0.7, k, h * 0.6), Color(1.0, 0.85, 0.45))
